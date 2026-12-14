package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.StructStream;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import com.adjust.sdk.Adjust;
import com.adjust.sdk.AdjustAttribution;
import com.adjust.sdk.AdjustDeeplink;
import com.adjust.sdk.AdjustEventFailure;
import com.adjust.sdk.AdjustEventSuccess;
import com.adjust.sdk.AdjustPlayStorePurchase;
import com.adjust.sdk.AdjustPlayStoreSubscription;
import com.adjust.sdk.AdjustPurchaseVerificationResult;
import com.adjust.sdk.AdjustRemoteTrigger;
import com.adjust.sdk.AdjustSessionFailure;
import com.adjust.sdk.AdjustSessionSuccess;
import com.adjust.sdk.AdjustStoreInfo;
import com.adjust.sdk.AdjustThirdPartySharingResult;
import com.adjust.sdk.LogLevel;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/**
 * GMAdjust on Android: the generated GMAdjustInterface implemented over the Adjust Android SDK v5.
 *
 * Threads: GameMaker calls these methods on its game thread. Adjust's static API is thread-safe (it queues work on
 * its own executor); only initSdk runs on the main thread, and adjust_init waits for it (up to 5 s) so its status
 * is real. Adjust calls its listeners on the main thread or its own threads; every answer goes back to GML through a
 * GMFunction, which ExtensionCore queues for the game thread (no second queue here).
 *
 * Every one-shot callback is called exactly once, also when the call fails before it reaches Adjust. Getters that
 * Adjust would leave waiting forever (adid, attribution before the first session) use Adjust's *WithTimeout variants.
 *
 * Listeners: what Adjust reports before GML sets a listener is kept (latest attribution / deep link / sharing
 * settings, up to 32 event, session and remote trigger results) and delivered when the listener is set.
 */
public class GMAdjust extends GMAdjustInternal {

    private static final String TAG = "yoyo";
    private static final String VERSION = "1.0.0";
    private static final long GETTER_TIMEOUT_MS = 10000;
    private static final int MAX_PENDING = 32;

    // AdjustListener order
    private static final int L_ATTRIBUTION = 0, L_EVENT = 1, L_SESSION = 2, L_DEFERRED = 3, L_DEEPLINK = 4,
            L_SKAN = 5, L_REMOTE = 6, L_SHARING = 7, L_COUNT = 8;

    private final Handler main = new Handler(Looper.getMainLooper());
    private final Object lock = new Object();

    private volatile boolean initialized = false;
    private volatile boolean processDeeplinks = true;
    private volatile String lastError = "";

    // guarded by lock
    private final GMFunction[] listeners = new GMFunction[L_COUNT];
    @SuppressWarnings("unchecked")
    private final ArrayDeque<StructStream>[] pending = new ArrayDeque[L_COUNT];
    private String launchDeeplinkSeen = null;   // the Intent data last handled, so a resume doesn't send it twice
    private boolean attRequestRunning = false;

    public GMAdjust() {
        for (int i = 0; i < L_COUNT; i++) pending[i] = new ArrayDeque<>();
    }

    // ------------------------------------------------------------------------------------------------ helpers

    private static Optional<Double> undefined() { return Optional.empty(); }

    private static String s(String v) { return v == null ? "" : v; }

    private Context context() {
        Activity a = RunnerActivity.CurrentActivity;
        return a == null ? null : a.getApplicationContext();
    }

    private AdjustStatus ok() {
        lastError = "";
        return AdjustStatus.Ok;
    }

    private AdjustStatus fail(AdjustStatus status, String fn, String what) {
        lastError = fn + ": " + what;
        Log.w(TAG, "GMAdjust: " + lastError);
        return status;
    }

    private StructStream result(AdjustStatus status, String message) {
        return new StructStream()
                .kv("success", status == AdjustStatus.Ok)
                .kv("status", status.value())
                .kv("error_message", message);
    }

    private StructStream okResult() { return result(AdjustStatus.Ok, ""); }

    /** Fails a one-shot call: records the error, calls the callback once with `extra` fields, releases it. */
    private AdjustStatus failCb(AdjustStatus status, String fn, String what, GMFunction cb, Extra extra) {
        fail(status, fn, what);
        StructStream r = result(status, lastError);
        extra.add(r);
        answer(cb, r);
        return status;
    }

    private interface Extra { void add(StructStream r); }

    private static void answer(GMFunction cb, StructStream r) {
        cb.call(r);
        cb.release();
    }

    private AdjustStatus notInitialized(String fn) {
        return fail(AdjustStatus.NotInitialized, fn, "call adjust_init first");
    }

    private AdjustStatus notInitializedCb(String fn, GMFunction cb, Extra extra) {
        return failCb(AdjustStatus.NotInitialized, fn, "call adjust_init first", cb, extra);
    }

    /** Sends a listener payload, or keeps it until the listener is set. */
    private void deliver(int kind, StructStream payload, boolean keepLatestOnly) {
        GMFunction l;
        synchronized (lock) {
            l = listeners[kind];
            if (l == null) {
                ArrayDeque<StructStream> q = pending[kind];
                if (keepLatestOnly) q.clear();
                q.addLast(payload);
                while (q.size() > MAX_PENDING) q.removeFirst();
                return;
            }
        }
        l.call(payload);
    }

    private AdjustStatus setListener(int kind, GMFunction cb) {
        GMFunction old;
        List<StructStream> queued;
        synchronized (lock) {
            old = listeners[kind];
            listeners[kind] = cb;
            queued = new ArrayList<>(pending[kind]);
            pending[kind].clear();
        }
        if (old != null) old.release();
        for (StructStream p : queued) cb.call(p);
        return ok();
    }

    private static List<String> list(Optional<List<String>> v) {
        return v.isPresent() ? v.get() : new ArrayList<>();
    }

    private static boolean wholeGroups(Optional<List<String>> v, int n) {
        return !v.isPresent() || v.get().size() % n == 0;
    }

    private static String json(org.json.JSONObject o) { return o == null ? "" : o.toString(); }

    static StructStream attributionStruct(AdjustAttribution a) {
        StructStream s = new StructStream()
                .kv("tracker_token", s(a.trackerToken))
                .kv("tracker_name", s(a.trackerName))
                .kv("network", s(a.network))
                .kv("campaign", s(a.campaign))
                .kv("adgroup", s(a.adgroup))
                .kv("creative", s(a.creative))
                .kv("click_label", s(a.clickLabel))
                .kv("cost_type", s(a.costType));
        if (a.costAmount != null && !a.costAmount.isNaN()) s.kv("cost_amount", a.costAmount.doubleValue());
        else s.kv("cost_amount", undefined());
        return s.kv("cost_currency", s(a.costCurrency))
                .kv("fb_install_referrer", s(a.fbInstallReferrer))
                .kv("json", s(a.jsonResponse));
    }

    private static StructStream verificationStruct(StructStream r, AdjustPurchaseVerificationResult v) {
        return r.kv("verification_status", v == null ? "not_verified" : s(v.getVerificationStatus()))
                .kv("code", v == null ? 0 : v.getCode())
                .kv("message", v == null ? "" : s(v.getMessage()));
    }

    private static final Extra X_NONE = r -> {};
    private static final Extra X_URL = r -> r.kv("url", "");
    private static final Extra X_VERIFY = r -> verificationStruct(r, null);

    // ------------------------------------------------------------------------------------------------ deep links in

    /** A deep link that opened the app: give it to Adjust (when wanted) and to the deeplink listener. */
    private void handleIncomingLink(Intent intent, String from) {
        if (intent == null) return;
        Uri data = intent.getData();
        if (data == null) return;
        String url = data.toString();
        synchronized (lock) {
            if (url.equals(launchDeeplinkSeen) && "resume".equals(from)) return;
            launchDeeplinkSeen = url;
        }
        Context ctx = context();
        if (initialized && processDeeplinks && ctx != null) Adjust.processDeeplink(new AdjustDeeplink(data), ctx);
        deliver(L_DEEPLINK, new StructStream().kv("url", url), true);
    }

    @Override
    public void onNewIntent(Intent newIntent) {
        try {
            handleIncomingLink(newIntent, "new_intent");
        } catch (Throwable t) {
            Log.e(TAG, "GMAdjust: onNewIntent", t);
        }
    }

    // ================================================================================================ setup

    @Override
    public boolean adjust_is_supported() { return true; }

    @Override
    public String adjust_get_version() { return "GMAdjust " + VERSION + " (Android)"; }

    @Override
    public String adjust_get_last_error() { return lastError; }

    @Override
    public AdjustStatus adjust_init(AdjustConfig c) {
        final String fn = "adjust_init";
        if (initialized) return fail(AdjustStatus.AlreadyInitialized, fn, "Adjust is already initialized");
        if (c.app_token() == null || c.app_token().isEmpty()) return fail(AdjustStatus.InvalidArgument, fn, "app_token is empty");
        if (c.environment() != 0 && c.environment() != 1)
            return fail(AdjustStatus.InvalidArgument, fn, "environment must be an AdjustEnvironment");
        int level = c.log_level().orElse(-1);
        if (level < -1 || level > 6) return fail(AdjustStatus.InvalidArgument, fn, "log_level must be an AdjustLogLevel");
        int strategy = c.url_strategy().orElse(0);
        if (strategy < 0 || strategy > 6) return fail(AdjustStatus.InvalidArgument, fn, "url_strategy must be an AdjustUrlStrategy");
        final Activity act = RunnerActivity.CurrentActivity;
        if (act == null) return fail(AdjustStatus.NoActivity, fn, "no Android activity yet");

        String env = c.environment() == 1 ? com.adjust.sdk.AdjustConfig.ENVIRONMENT_PRODUCTION
                                          : com.adjust.sdk.AdjustConfig.ENVIRONMENT_SANDBOX;
        // allowSuppressLogLevel: lets Production use Suppress, as the docs ask
        final com.adjust.sdk.AdjustConfig cfg =
                new com.adjust.sdk.AdjustConfig(act.getApplicationContext(), c.app_token(), env, level == 6);
        if (!cfg.isValid()) return fail(AdjustStatus.InvalidArgument, fn, "Adjust refused the config (app token must be 12 characters)");

        if (level >= 0) {
            LogLevel[] map = { LogLevel.VERBOSE, LogLevel.DEBUG, LogLevel.INFO, LogLevel.WARN, LogLevel.ERROR,
                               LogLevel.ASSERT, LogLevel.SUPPRESS };
            cfg.setLogLevel(map[level]);
        }
        switch (strategy) {
            case 1: cfg.setUrlStrategy(Arrays.asList("adjust.net.in", "adjust.com"), true, false); break;
            case 2: cfg.setUrlStrategy(Arrays.asList("adjust.world", "adjust.com"), true, false); break;
            case 3: cfg.setUrlStrategy(Arrays.asList("adjust.cn"), true, false); break;
            case 4: cfg.setUrlStrategy(Arrays.asList("eu.adjust.com"), true, true); break;
            case 5: cfg.setUrlStrategy(Arrays.asList("tr.adjust.com"), true, true); break;
            case 6: cfg.setUrlStrategy(Arrays.asList("us.adjust.com"), true, true); break;
            default: break;
        }
        c.default_tracker().filter(v -> !v.isEmpty()).ifPresent(cfg::setDefaultTracker);
        c.external_device_id().filter(v -> !v.isEmpty()).ifPresent(cfg::setExternalDeviceId);
        if (c.send_in_background().orElse(false)) cfg.enableSendingInBackground();
        if (c.cost_data_in_attribution().orElse(false)) cfg.enableCostDataInAttribution();
        if (c.coppa_compliance().orElse(false)) cfg.enableCoppaCompliance();
        if (c.play_store_kids_compliance().orElse(false)) cfg.enablePlayStoreKidsCompliance();
        if (c.device_ids_reading_once().orElse(false)) cfg.enableDeviceIdsReadingOnce();
        if (c.first_session_delay().orElse(false)) cfg.enableFirstSessionDelay();
        if (c.preinstall_tracking().orElse(false)) cfg.enablePreinstallTracking();
        c.event_deduplication_ids_max_size().filter(v -> v > 0).ifPresent(cfg::setEventDeduplicationIdsMaxSize);
        c.fb_app_id().filter(v -> !v.isEmpty()).ifPresent(cfg::setFbAppId);
        if (c.store_name().filter(v -> !v.isEmpty()).isPresent()) {
            AdjustStoreInfo info = new AdjustStoreInfo(c.store_name().get());
            c.store_app_id().filter(v -> !v.isEmpty()).ifPresent(info::setStoreAppId);
            cfg.setStoreInfo(info);
        }
        final boolean launchDeferred = c.launch_deferred_deeplink().orElse(true);
        processDeeplinks = c.process_deeplinks().orElse(true);

        cfg.setOnAttributionChangedListener(a -> { if (a != null) deliver(L_ATTRIBUTION, attributionStruct(a), true); });
        cfg.setOnEventTrackingSucceededListener((AdjustEventSuccess e) -> deliver(L_EVENT, new StructStream()
                .kv("success", true).kv("event_token", s(e.eventToken)).kv("callback_id", s(e.callbackId))
                .kv("message", s(e.message)).kv("timestamp", s(e.timestamp)).kv("adid", s(e.adid))
                .kv("will_retry", false).kv("json", json(e.jsonResponse)), false));
        cfg.setOnEventTrackingFailedListener((AdjustEventFailure e) -> deliver(L_EVENT, new StructStream()
                .kv("success", false).kv("event_token", s(e.eventToken)).kv("callback_id", s(e.callbackId))
                .kv("message", s(e.message)).kv("timestamp", s(e.timestamp)).kv("adid", s(e.adid))
                .kv("will_retry", e.willRetry).kv("json", json(e.jsonResponse)), false));
        cfg.setOnSessionTrackingSucceededListener((AdjustSessionSuccess e) -> deliver(L_SESSION, new StructStream()
                .kv("success", true).kv("message", s(e.message)).kv("timestamp", s(e.timestamp)).kv("adid", s(e.adid))
                .kv("will_retry", false).kv("json", json(e.jsonResponse)), false));
        cfg.setOnSessionTrackingFailedListener((AdjustSessionFailure e) -> deliver(L_SESSION, new StructStream()
                .kv("success", false).kv("message", s(e.message)).kv("timestamp", s(e.timestamp)).kv("adid", s(e.adid))
                .kv("will_retry", e.willRetry).kv("json", json(e.jsonResponse)), false));
        cfg.setOnDeferredDeeplinkResponseListener(uri -> {
            deliver(L_DEFERRED, new StructStream().kv("url", uri == null ? "" : uri.toString()), true);
            return launchDeferred;
        });
        cfg.setOnRemoteTriggerListener((AdjustRemoteTrigger t) -> deliver(L_REMOTE, new StructStream()
                .kv("label", s(t.getLabel())).kv("payload", json(t.getPayload())), false));
        cfg.setOnThirdPartySharingSettingsChangedListener((AdjustThirdPartySharingResult r) -> deliver(L_SHARING,
                new StructStream().kv("settings", r == null ? "" : s(r.getThirdPartySharingSettingsJson())), true));

        // initSdk on the main thread (Adjust's lifecycle observer); wait so the status is real
        final String[] error = { "timed out waiting for the main thread" };
        final CountDownLatch done = new CountDownLatch(1);
        Runnable work = () -> {
            try {
                Adjust.initSdk(cfg);
                error[0] = null;
            } catch (Throwable t) {
                error[0] = t.getClass().getSimpleName() + ": " + t.getMessage();
            } finally {
                done.countDown();
            }
        };
        if (Looper.myLooper() == Looper.getMainLooper()) work.run(); else main.post(work);
        try {
            done.await(5, TimeUnit.SECONDS);
        } catch (InterruptedException ignored) {
            Thread.currentThread().interrupt();
        }
        if (error[0] != null) return fail(AdjustStatus.SdkError, fn, error[0]);
        initialized = true;

        // The link that started the game (a cold start from a URL scheme / App Link)
        try {
            handleIncomingLink(act.getIntent(), "launch");
        } catch (Throwable t) {
            Log.e(TAG, "GMAdjust: launch intent", t);
        }
        return ok();
    }

    @Override
    public boolean adjust_is_initialized() { return initialized; }

    @Override
    public void adjust_shutdown() {
        // Adjust keeps running (it has no teardown in its public API): only drop what calls back into GML
        GMFunction[] old;
        synchronized (lock) {
            old = listeners.clone();
            Arrays.fill(listeners, null);
            for (ArrayDeque<StructStream> q : pending) q.clear();
        }
        for (GMFunction f : old) if (f != null) f.release();
    }

    @Override
    public void onResume() {
        // A singleTask relaunch from a link may reach the activity's intent without onNewIntent on some launchers
        try {
            Activity a = RunnerActivity.CurrentActivity;
            if (initialized && a != null) handleIncomingLink(a.getIntent(), "resume");
        } catch (Throwable t) {
            Log.e(TAG, "GMAdjust: onResume", t);
        }
    }

    // ================================================================================================ listeners

    @Override public AdjustStatus adjust_set_attribution_listener(GMFunction cb) { return setListener(L_ATTRIBUTION, cb); }
    @Override public AdjustStatus adjust_set_event_listener(GMFunction cb) { return setListener(L_EVENT, cb); }
    @Override public AdjustStatus adjust_set_session_listener(GMFunction cb) { return setListener(L_SESSION, cb); }
    @Override public AdjustStatus adjust_set_deferred_deeplink_listener(GMFunction cb) { return setListener(L_DEFERRED, cb); }
    @Override public AdjustStatus adjust_set_deeplink_listener(GMFunction cb) { return setListener(L_DEEPLINK, cb); }
    @Override public AdjustStatus adjust_set_remote_trigger_listener(GMFunction cb) { return setListener(L_REMOTE, cb); }
    @Override public AdjustStatus adjust_set_third_party_sharing_listener(GMFunction cb) { return setListener(L_SHARING, cb); }

    @Override
    public AdjustStatus adjust_set_skan_listener(GMFunction cb) {
        cb.release();
        return fail(AdjustStatus.NotSupported, "adjust_set_skan_listener", "SKAdNetwork is iOS only");
    }

    @Override
    public AdjustStatus adjust_remove_listener(AdjustListener listener) {
        if (listener == null) return fail(AdjustStatus.InvalidArgument, "adjust_remove_listener", "listener must be an AdjustListener");
        GMFunction old;
        synchronized (lock) {
            old = listeners[listener.value()];
            listeners[listener.value()] = null;
        }
        if (old != null) old.release();
        return ok();
    }

    // ================================================================================================ tracking

    private static void addParams(List<String> kv, boolean partner, com.adjust.sdk.AdjustEvent e) {
        for (int i = 0; i + 1 < kv.size(); i += 2) {
            if (partner) e.addPartnerParameter(kv.get(i), kv.get(i + 1));
            else e.addCallbackParameter(kv.get(i), kv.get(i + 1));
        }
    }

    /** Builds Adjust's event, or returns null after recording why not. */
    private com.adjust.sdk.AdjustEvent buildEvent(String fn, AdjustEvent e) {
        if (e.event_token() == null || e.event_token().isEmpty()) { fail(AdjustStatus.InvalidArgument, fn, "event_token is empty"); return null; }
        if (e.revenue().isPresent() && !e.currency().filter(v -> !v.isEmpty()).isPresent()) {
            fail(AdjustStatus.InvalidArgument, fn, "revenue needs a currency");
            return null;
        }
        if (!wholeGroups(e.callback_params(), 2) || !wholeGroups(e.partner_params(), 2)) {
            fail(AdjustStatus.InvalidArgument, fn, "params must be [key, value, ...] pairs");
            return null;
        }
        com.adjust.sdk.AdjustEvent ev = new com.adjust.sdk.AdjustEvent(e.event_token());
        if (e.revenue().isPresent()) ev.setRevenue(e.revenue().get(), e.currency().get());
        e.deduplication_id().filter(v -> !v.isEmpty()).ifPresent(ev::setDeduplicationId);
        e.callback_id().filter(v -> !v.isEmpty()).ifPresent(ev::setCallbackId);
        e.product_id().filter(v -> !v.isEmpty()).ifPresent(ev::setProductId);
        e.purchase_token().filter(v -> !v.isEmpty()).ifPresent(ev::setPurchaseToken);
        addParams(list(e.callback_params()), false, ev);
        addParams(list(e.partner_params()), true, ev);
        return ev;
    }

    @Override
    public AdjustStatus adjust_track_event(AdjustEvent e) {
        final String fn = "adjust_track_event";
        if (!initialized) return notInitialized(fn);
        com.adjust.sdk.AdjustEvent ev = buildEvent(fn, e);
        if (ev == null) return AdjustStatus.InvalidArgument;
        Adjust.trackEvent(ev);
        return ok();
    }

    @Override
    public AdjustStatus adjust_track_ad_revenue(AdjustAdRevenue a) {
        final String fn = "adjust_track_ad_revenue";
        if (!initialized) return notInitialized(fn);
        if (a.source() == null || a.source().isEmpty()) return fail(AdjustStatus.InvalidArgument, fn, "source is empty");
        if (a.revenue().isPresent() && !a.currency().filter(v -> !v.isEmpty()).isPresent())
            return fail(AdjustStatus.InvalidArgument, fn, "revenue needs a currency");
        if (!wholeGroups(a.callback_params(), 2) || !wholeGroups(a.partner_params(), 2))
            return fail(AdjustStatus.InvalidArgument, fn, "params must be [key, value, ...] pairs");
        com.adjust.sdk.AdjustAdRevenue r = new com.adjust.sdk.AdjustAdRevenue(a.source());
        if (a.revenue().isPresent()) r.setRevenue(a.revenue().get(), a.currency().get());
        a.ad_impressions_count().ifPresent(r::setAdImpressionsCount);
        a.network().filter(v -> !v.isEmpty()).ifPresent(r::setAdRevenueNetwork);
        a.unit().filter(v -> !v.isEmpty()).ifPresent(r::setAdRevenueUnit);
        a.placement().filter(v -> !v.isEmpty()).ifPresent(r::setAdRevenuePlacement);
        List<String> cp = list(a.callback_params()), pp = list(a.partner_params());
        for (int i = 0; i + 1 < cp.size(); i += 2) r.addCallbackParameter(cp.get(i), cp.get(i + 1));
        for (int i = 0; i + 1 < pp.size(); i += 2) r.addPartnerParameter(pp.get(i), pp.get(i + 1));
        Adjust.trackAdRevenue(r);
        return ok();
    }

    @Override
    public AdjustStatus adjust_track_subscription(AdjustSubscription sub) {
        final String fn = "adjust_track_subscription";
        if (!initialized) return notInitialized(fn);
        if (sub.currency().isEmpty() || sub.transaction_id().isEmpty())
            return fail(AdjustStatus.InvalidArgument, fn, "currency and transaction_id (the order id) are required");
        if (!sub.product_id().filter(v -> !v.isEmpty()).isPresent() || !sub.purchase_token().filter(v -> !v.isEmpty()).isPresent())
            return fail(AdjustStatus.InvalidArgument, fn, "product_id and purchase_token are required on Android");
        if (!wholeGroups(sub.callback_params(), 2) || !wholeGroups(sub.partner_params(), 2))
            return fail(AdjustStatus.InvalidArgument, fn, "params must be [key, value, ...] pairs");
        // Google Play prices are micros
        long micros = Math.round(sub.price() * 1000000.0);
        AdjustPlayStoreSubscription p = new AdjustPlayStoreSubscription(micros, sub.currency(), sub.product_id().get(),
                sub.transaction_id(), sub.signature().orElse(""), sub.purchase_token().get());
        sub.purchase_time_ms().ifPresent(t -> p.setPurchaseTime(Math.round(t)));
        List<String> cp = list(sub.callback_params()), pp = list(sub.partner_params());
        for (int i = 0; i + 1 < cp.size(); i += 2) p.addCallbackParameter(cp.get(i), cp.get(i + 1));
        for (int i = 0; i + 1 < pp.size(); i += 2) p.addPartnerParameter(pp.get(i), pp.get(i + 1));
        Adjust.trackPlayStoreSubscription(p);
        return ok();
    }

    @Override
    public AdjustStatus adjust_verify_purchase(AdjustPurchase purchase, GMFunction cb) {
        final String fn = "adjust_verify_purchase";
        if (!initialized) return notInitializedCb(fn, cb, X_VERIFY);
        if (purchase.product_id().isEmpty()) return failCb(AdjustStatus.InvalidArgument, fn, "product_id is empty", cb, X_VERIFY);
        String token = purchase.purchase_token().orElse("");
        if (token.isEmpty()) return failCb(AdjustStatus.InvalidArgument, fn, "purchase_token is required on Android", cb, X_VERIFY);
        Adjust.verifyPlayStorePurchase(new AdjustPlayStorePurchase(purchase.product_id(), token),
                v -> answer(cb, verificationStruct(okResult(), v)));
        return ok();
    }

    @Override
    public AdjustStatus adjust_verify_and_track_purchase(AdjustEvent e, GMFunction cb) {
        final String fn = "adjust_verify_and_track_purchase";
        if (!initialized) return notInitializedCb(fn, cb, X_VERIFY);
        com.adjust.sdk.AdjustEvent ev = buildEvent(fn, e);
        if (ev == null) {
            StructStream r = result(AdjustStatus.InvalidArgument, lastError);
            answer(cb, verificationStruct(r, null));
            return AdjustStatus.InvalidArgument;
        }
        if (!e.product_id().filter(v -> !v.isEmpty()).isPresent() || !e.purchase_token().filter(v -> !v.isEmpty()).isPresent())
            return failCb(AdjustStatus.InvalidArgument, fn, "the event needs product_id and purchase_token on Android", cb, X_VERIFY);
        Adjust.verifyAndTrackPlayStorePurchase(ev, v -> answer(cb, verificationStruct(okResult(), v)));
        return ok();
    }

    // Global parameters: Adjust keeps them before initSdk too
    @Override
    public AdjustStatus adjust_add_global_callback_parameter(String key, String value) {
        if (key.isEmpty()) return fail(AdjustStatus.InvalidArgument, "adjust_add_global_callback_parameter", "key is empty");
        Adjust.addGlobalCallbackParameter(key, value);
        return ok();
    }

    @Override
    public AdjustStatus adjust_remove_global_callback_parameter(String key) {
        if (key.isEmpty()) return fail(AdjustStatus.InvalidArgument, "adjust_remove_global_callback_parameter", "key is empty");
        Adjust.removeGlobalCallbackParameter(key);
        return ok();
    }

    @Override
    public AdjustStatus adjust_remove_global_callback_parameters() {
        Adjust.removeGlobalCallbackParameters();
        return ok();
    }

    @Override
    public AdjustStatus adjust_add_global_partner_parameter(String key, String value) {
        if (key.isEmpty()) return fail(AdjustStatus.InvalidArgument, "adjust_add_global_partner_parameter", "key is empty");
        Adjust.addGlobalPartnerParameter(key, value);
        return ok();
    }

    @Override
    public AdjustStatus adjust_remove_global_partner_parameter(String key) {
        if (key.isEmpty()) return fail(AdjustStatus.InvalidArgument, "adjust_remove_global_partner_parameter", "key is empty");
        Adjust.removeGlobalPartnerParameter(key);
        return ok();
    }

    @Override
    public AdjustStatus adjust_remove_global_partner_parameters() {
        Adjust.removeGlobalPartnerParameters();
        return ok();
    }

    // ================================================================================================ state, privacy

    // Adjust remembers these before initSdk too (applied when it starts)
    @Override public AdjustStatus adjust_enable() { Adjust.enable(); return ok(); }
    @Override public AdjustStatus adjust_disable() { Adjust.disable(); return ok(); }
    @Override public AdjustStatus adjust_switch_to_offline_mode() { Adjust.switchToOfflineMode(); return ok(); }
    @Override public AdjustStatus adjust_switch_back_to_online_mode() { Adjust.switchBackToOnlineMode(); return ok(); }

    @Override
    public AdjustStatus adjust_is_enabled(GMFunction cb) {
        final String fn = "adjust_is_enabled";
        if (!initialized) return notInitializedCb(fn, cb, r -> r.kv("enabled", false));
        Context ctx = context();
        if (ctx == null) return failCb(AdjustStatus.NoActivity, fn, "no Android activity", cb, r -> r.kv("enabled", false));
        Adjust.isEnabled(ctx, enabled -> answer(cb, okResult().kv("enabled", enabled)));
        return ok();
    }

    @Override
    public AdjustStatus adjust_gdpr_forget_me() {
        Context ctx = context();
        if (ctx == null) return fail(AdjustStatus.NoActivity, "adjust_gdpr_forget_me", "no Android activity");
        Adjust.gdprForgetMe(ctx);
        return ok();
    }

    @Override
    public AdjustStatus adjust_track_third_party_sharing(AdjustThirdPartySharing s) {
        final String fn = "adjust_track_third_party_sharing";
        if (!wholeGroups(s.granular_options(), 3) || !wholeGroups(s.partner_sharing_settings(), 3))
            return fail(AdjustStatus.InvalidArgument, fn, "granular_options / partner_sharing_settings must be [partner, key, value, ...] triples");
        com.adjust.sdk.AdjustThirdPartySharing t = new com.adjust.sdk.AdjustThirdPartySharing(s.enabled().orElse(null));
        List<String> g = list(s.granular_options()), p = list(s.partner_sharing_settings());
        for (int i = 0; i + 2 < g.size(); i += 3) t.addGranularOption(g.get(i), g.get(i + 1), g.get(i + 2));
        for (int i = 0; i + 2 < p.size(); i += 3) {
            String v = p.get(i + 2);
            if (!"true".equalsIgnoreCase(v) && !"false".equalsIgnoreCase(v) && !"1".equals(v) && !"0".equals(v))
                return fail(AdjustStatus.InvalidArgument, fn, "partner_sharing_settings values must be \"true\" or \"false\"");
            t.addPartnerSharingSetting(p.get(i), p.get(i + 1), "true".equalsIgnoreCase(v) || "1".equals(v));
        }
        Adjust.trackThirdPartySharing(t);
        return ok();
    }

    @Override
    public AdjustStatus adjust_set_google_dma_consent(boolean eea, boolean adPersonalization, boolean adUserData) {
        com.adjust.sdk.AdjustThirdPartySharing t = new com.adjust.sdk.AdjustThirdPartySharing(null);
        t.addGranularOption("google_dma", "eea", eea ? "1" : "0");
        t.addGranularOption("google_dma", "ad_personalization", adPersonalization ? "1" : "0");
        t.addGranularOption("google_dma", "ad_user_data", adUserData ? "1" : "0");
        Adjust.trackThirdPartySharing(t);
        return ok();
    }

    @Override
    public AdjustStatus adjust_track_measurement_consent(boolean enabled) {
        Adjust.trackMeasurementConsent(enabled);
        return ok();
    }

    @Override
    public AdjustStatus adjust_set_push_token(String token) {
        final String fn = "adjust_set_push_token";
        if (token.isEmpty()) return fail(AdjustStatus.InvalidArgument, fn, "token is empty");
        Context ctx = context();
        if (ctx == null) return fail(AdjustStatus.NoActivity, fn, "no Android activity");
        Adjust.setPushToken(token, ctx);
        return ok();
    }

    @Override
    public AdjustStatus adjust_set_referrer(String referrer) {
        final String fn = "adjust_set_referrer";
        if (referrer.isEmpty()) return fail(AdjustStatus.InvalidArgument, fn, "referrer is empty");
        Context ctx = context();
        if (ctx == null) return fail(AdjustStatus.NoActivity, fn, "no Android activity");
        Adjust.setReferrer(referrer, ctx);
        return ok();
    }

    @Override
    public AdjustStatus adjust_end_first_session_delay() {
        if (!initialized) return notInitialized("adjust_end_first_session_delay");
        Adjust.endFirstSessionDelay();
        return ok();
    }

    @Override
    public AdjustStatus adjust_set_coppa_compliance_in_delay(boolean enabled) {
        if (!initialized) return notInitialized("adjust_set_coppa_compliance_in_delay");
        if (enabled) Adjust.enableCoppaComplianceInDelay(); else Adjust.disableCoppaComplianceInDelay();
        return ok();
    }

    @Override
    public AdjustStatus adjust_set_play_store_kids_compliance_in_delay(boolean enabled) {
        if (!initialized) return notInitialized("adjust_set_play_store_kids_compliance_in_delay");
        if (enabled) Adjust.enablePlayStoreKidsComplianceInDelay(); else Adjust.disablePlayStoreKidsComplianceInDelay();
        return ok();
    }

    @Override
    public AdjustStatus adjust_set_external_device_id_in_delay(String id) {
        if (!initialized) return notInitialized("adjust_set_external_device_id_in_delay");
        Adjust.setExternalDeviceIdInDelay(id);
        return ok();
    }

    // ================================================================================================ deep links

    private static Uri parse(String url) {
        try {
            Uri u = Uri.parse(url);
            return (u == null || u.getScheme() == null) ? null : u;
        } catch (Throwable t) {
            return null;
        }
    }

    @Override
    public AdjustStatus adjust_process_deeplink(String url, String referrer) {
        final String fn = "adjust_process_deeplink";
        Uri u = parse(url);
        if (u == null) return fail(AdjustStatus.InvalidArgument, fn, "url is not a URL (it needs a scheme)");
        Context ctx = context();
        if (ctx == null) return fail(AdjustStatus.NoActivity, fn, "no Android activity");
        AdjustDeeplink d = new AdjustDeeplink(u);
        Uri r = referrer.isEmpty() ? null : parse(referrer);
        if (r != null) d.setReferrer(r);
        Adjust.processDeeplink(d, ctx);
        return ok();
    }

    @Override
    public AdjustStatus adjust_process_and_resolve_deeplink(String url, GMFunction cb) {
        final String fn = "adjust_process_and_resolve_deeplink";
        Uri u = parse(url);
        if (u == null) return failCb(AdjustStatus.InvalidArgument, fn, "url is not a URL (it needs a scheme)", cb, X_URL);
        Context ctx = context();
        if (ctx == null) return failCb(AdjustStatus.NoActivity, fn, "no Android activity", cb, X_URL);
        // Adjust keeps one pending resolution before initSdk: a second one would replace it and never call back
        if (!initialized) return notInitializedCb(fn, cb, X_URL);
        Adjust.processAndResolveDeeplink(new AdjustDeeplink(u), ctx, resolved -> answer(cb, okResult().kv("url", s(resolved))));
        return ok();
    }

    @Override
    public AdjustStatus adjust_get_last_deeplink(GMFunction cb) {
        final String fn = "adjust_get_last_deeplink";
        Context ctx = context();
        if (ctx == null) return failCb(AdjustStatus.NoActivity, fn, "no Android activity", cb, X_URL);
        Adjust.getLastDeeplink(ctx, uri -> answer(cb, okResult().kv("url", uri == null ? "" : uri.toString())));
        return ok();
    }

    // ================================================================================================ ids

    @Override
    public AdjustStatus adjust_get_adid(GMFunction cb) {
        final String fn = "adjust_get_adid";
        if (!initialized) return notInitializedCb(fn, cb, r -> r.kv("adid", ""));
        Context ctx = context();
        if (ctx == null) return failCb(AdjustStatus.NoActivity, fn, "no Android activity", cb, r -> r.kv("adid", ""));
        Adjust.getAdidWithTimeout(ctx, GETTER_TIMEOUT_MS, adid -> answer(cb, okResult().kv("adid", s(adid))));
        return ok();
    }

    @Override
    public AdjustStatus adjust_get_attribution(GMFunction cb) {
        final String fn = "adjust_get_attribution";
        if (!initialized) return notInitializedCb(fn, cb, r -> r.kv("attribution", undefined()));
        Context ctx = context();
        if (ctx == null) return failCb(AdjustStatus.NoActivity, fn, "no Android activity", cb, r -> r.kv("attribution", undefined()));
        Adjust.getAttributionWithTimeout(ctx, GETTER_TIMEOUT_MS, a -> {
            StructStream r = okResult();
            if (a == null) r.kv("attribution", undefined()); else r.kv("attribution", attributionStruct(a));
            answer(cb, r);
        });
        return ok();
    }

    @Override
    public AdjustStatus adjust_get_advertising_id(GMFunction cb) {
        final String fn = "adjust_get_advertising_id";
        Context ctx = context();
        if (ctx == null) return failCb(AdjustStatus.NoActivity, fn, "no Android activity", cb, r -> r.kv("advertising_id", ""));
        Adjust.getGoogleAdId(ctx, id -> answer(cb, okResult().kv("advertising_id", s(id))));
        return ok();
    }

    @Override
    public AdjustStatus adjust_get_vendor_id(GMFunction cb) {
        final String fn = "adjust_get_vendor_id";
        Context ctx = context();
        if (ctx == null) return failCb(AdjustStatus.NoActivity, fn, "no Android activity", cb, r -> r.kv("vendor_id", ""));
        Adjust.getAmazonAdId(ctx, id -> answer(cb, okResult().kv("vendor_id", s(id))));
        return ok();
    }

    @Override
    public AdjustStatus adjust_get_sdk_version(GMFunction cb) {
        Adjust.getSdkVersion(v -> answer(cb, okResult().kv("sdk_version", s(v))));
        return ok();
    }

    // ================================================================================================ iOS only

    @Override
    public AdjustStatus adjust_request_tracking_authorization(GMFunction cb) {
        return failCb(AdjustStatus.NotSupported, "adjust_request_tracking_authorization", "App Tracking Transparency is iOS only", cb,
                r -> r.kv("att_status", AdjustAttStatus.Unavailable.value()));
    }

    @Override
    public AdjustAttStatus adjust_get_tracking_authorization_status() { return AdjustAttStatus.Unavailable; }

    @Override
    public AdjustStatus adjust_update_skan_conversion_value(int value, String coarse, boolean lock, GMFunction cb) {
        final String fn = "adjust_update_skan_conversion_value";
        if (value < 0 || value > 63) return failCb(AdjustStatus.InvalidArgument, fn, "conversion_value must be 0-63", cb, X_NONE);
        return failCb(AdjustStatus.NotSupported, fn, "SKAdNetwork is iOS only", cb, X_NONE);
    }
}
