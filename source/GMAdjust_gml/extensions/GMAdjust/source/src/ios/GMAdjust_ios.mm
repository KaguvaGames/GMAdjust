// GMAdjust on iOS: the generated GMAdjustInterface implemented over the Adjust iOS SDK v5 (Objective-C API).
//
// The game links Adjust from CocoaPods (pod 'Adjust', the extension's iOS injection); this static library is
// compiled against the same version's headers only (third_party/AdjustSdk.xcframework). Objective-C messages bind at
// run time, so the two builds always match.
//
// Threads: GameMaker calls these methods on the main thread. Adjust calls its delegate and completion blocks on its
// own queues or the main thread. Shared state is guarded by one mutex; callbacks (gm::wire::GMFunction) are
// thread-safe and are queued by ExtensionCore for the game's thread (no second queue here).
//
// Every one-shot callback is called exactly once, also when the call fails before reaching Adjust. Getters that
// Adjust could leave waiting (adid, attribution before the first session) use Adjust's timeout variants.
//
// Deep links: GameMaker's app delegate is not ours, so GMAdjust adds itself to it when the app finishes launching:
// application:openURL:options: and application:continueUserActivity:restorationHandler: are wrapped (the original
// still runs). Links that arrive before adjust_init are kept and sent to Adjust when it starts.

#import "GMAdjust_ios.h"

#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <AdjustSdk/AdjustSdk.h>

#include "common/GMAdjust_common.h"

#include <array>
#include <deque>
#include <functional>
#include <mutex>
#include <optional>
#include <string>
#include <vector>

using gm::wire::GMFunction;
using gm::wire::StructStream;
using namespace gm_enums;
using namespace gm_structs;

namespace
{
    constexpr NSInteger kGetterTimeoutMs = 10000;
    constexpr size_t kMaxPending = 32;

    enum : int { L_ATTRIBUTION = 0, L_EVENT, L_SESSION, L_DEFERRED, L_DEEPLINK, L_SKAN, L_REMOTE, L_SHARING, L_COUNT };

    std::string str(NSString* s) { return s && s.UTF8String ? std::string(s.UTF8String) : std::string(); }

    NSString* ns(std::string_view s)
    {
        NSString* r = [[NSString alloc] initWithBytes:s.data() length:s.size() encoding:NSUTF8StringEncoding];
        return r ? r : @"";
    }

    NSString* ns(const std::string& s) { return ns(std::string_view(s)); }
    NSString* ns(const std::optional<std::string>& s) { return s && !s->empty() ? ns(*s) : nil; }

    std::string json_text(id obj)
    {
        if (!obj || ![NSJSONSerialization isValidJSONObject:obj]) return std::string();
        NSData* d = [NSJSONSerialization dataWithJSONObject:obj options:0 error:nil];
        if (!d) return std::string();
        return std::string((const char*)d.bytes, d.length);
    }

    // ------------------------------------------------------------------------------------------------ state

    std::mutex g_lock;
    bool g_initialized = false;                      // under g_lock
    bool g_launch_deferred = true;                   // read by the delegate
    bool g_process_deeplinks = true;
    bool g_att_running = false;                      // under g_lock
    std::array<std::optional<GMFunction>, L_COUNT> g_listeners;      // under g_lock
    std::array<std::deque<StructStream>, L_COUNT> g_pending;          // under g_lock
    std::vector<NSURL*> g_links_before_init;                          // under g_lock

    bool initialized()
    {
        std::lock_guard<std::mutex> lock(g_lock);
        return g_initialized;
    }

    // Sends a listener payload, or keeps it until the listener is set
    void deliver(int kind, StructStream payload, bool keep_latest_only)
    {
        std::optional<GMFunction> l;
        {
            std::lock_guard<std::mutex> lock(g_lock);
            l = g_listeners[kind];
            if (!l)
            {
                auto& q = g_pending[kind];
                if (keep_latest_only) q.clear();
                q.push_back(std::move(payload));
                while (q.size() > kMaxPending) q.pop_front();
                return;
            }
        }
        l->call(payload);
    }

    AdjustStatus set_listener(int kind, const GMFunction& cb)
    {
        std::deque<StructStream> queued;
        {
            std::lock_guard<std::mutex> lock(g_lock);
            g_listeners[kind] = cb;            // the old one is released when its last copy goes
            queued.swap(g_pending[kind]);
        }
        for (auto& p : queued) cb.call(p);
        gmadj::set_last_error(std::string());
        return AdjustStatus::Ok;
    }

    AdjustStatus ok()
    {
        gmadj::set_last_error(std::string());
        return AdjustStatus::Ok;
    }

    AdjustStatus fail(AdjustStatus status, const char* fn, const std::string& what)
    {
        std::string text = std::string(fn) + ": " + what;
        NSLog(@"GMAdjust: %s", text.c_str());
        gmadj::set_last_error(text);
        return status;
    }

    // Fails a one-shot call: records the error and calls the callback once with `extra` fields
    template <typename Extra>
    AdjustStatus fail_cb(AdjustStatus status, const char* fn, const std::string& what, const GMFunction& cb, Extra&& extra)
    {
        fail(status, fn, what);
        StructStream r = gmadj::make_result((std::int32_t)status, gmadj::last_error());
        extra(r);
        cb.call(r);
        return status;
    }

    void x_none(StructStream&) {}
    void x_url(StructStream& r) { r.add("url", std::string()); }

    void add_verification(StructStream& r, ADJPurchaseVerificationResult* v)
    {
        r.add("verification_status", v ? str(v.verificationStatus) : std::string("not_verified"));
        r.add("code", (std::int32_t)(v ? v.code : 0));
        r.add("message", v ? str(v.message) : std::string());
    }

    void x_verify(StructStream& r) { add_verification(r, nil); }

    template <typename Extra>
    AdjustStatus not_initialized_cb(const char* fn, const GMFunction& cb, Extra&& extra)
    {
        return fail_cb(AdjustStatus::NotInitialized, fn, "call adjust_init first", cb, std::forward<Extra>(extra));
    }

    AdjustStatus not_initialized(const char* fn) { return fail(AdjustStatus::NotInitialized, fn, "call adjust_init first"); }

    bool whole_groups(const std::optional<std::vector<std::string>>& v, size_t n) { return !v || v->size() % n == 0; }

    StructStream attribution_struct(ADJAttribution* a)
    {
        StructStream s;
        s.add("tracker_token", str(a.trackerToken));
        s.add("tracker_name", str(a.trackerName));
        s.add("network", str(a.network));
        s.add("campaign", str(a.campaign));
        s.add("adgroup", str(a.adgroup));
        s.add("creative", str(a.creative));
        s.add("click_label", str(a.clickLabel));
        s.add("cost_type", str(a.costType));
        if (a.costAmount) s.addKeyValue("cost_amount", std::optional<double>(a.costAmount.doubleValue));
        else s.addKeyValue("cost_amount", std::optional<double>());
        s.add("cost_currency", str(a.costCurrency));
        s.add("fb_install_referrer", std::string());
        s.add("json", json_text(a.jsonResponse));
        return s;
    }

    // ------------------------------------------------------------------------------------------------ deep links in

    void handle_incoming_link(NSURL* url)
    {
        if (!url) return;
        bool send_now = false;
        {
            std::lock_guard<std::mutex> lock(g_lock);
            if (g_initialized) send_now = g_process_deeplinks;
            else g_links_before_init.push_back(url);
        }
        if (send_now)
        {
            ADJDeeplink* d = [[ADJDeeplink alloc] initWithDeeplink:url];
            if (d) [Adjust processDeeplink:d];
        }
        StructStream p;
        p.add("url", str(url.absoluteString));
        deliver(L_DEEPLINK, std::move(p), true);
    }

    // Wraps one app delegate method; `make` builds the new IMP from the original (nullptr when there was none)
    void wrap_delegate_method(Class cls, SEL sel, const char* types, id (^make)(IMP original))
    {
        Method m = class_getInstanceMethod(cls, sel);
        IMP original = m ? method_getImplementation(m) : nullptr;
        IMP replacement = imp_implementationWithBlock(make(original));
        if (!class_addMethod(cls, sel, replacement, types)) method_setImplementation(m, replacement);
    }

    void hook_app_delegate()
    {
        id<UIApplicationDelegate> delegate = UIApplication.sharedApplication.delegate;
        if (!delegate) return;
        Class cls = [delegate class];
        static bool hooked = false;
        if (hooked) return;
        hooked = true;

        SEL open_sel = @selector(application:openURL:options:);
        wrap_delegate_method(cls, open_sel, "B@:@@@", ^id(IMP original) {
            return ^BOOL(id self_, UIApplication* app, NSURL* url, NSDictionary* options) {
                handle_incoming_link(url);
                if (original)
                    return ((BOOL(*)(id, SEL, UIApplication*, NSURL*, NSDictionary*))(void*)original)(self_, open_sel, app, url, options);
                // Only the old delegate method exists: iOS skips it once the new one does, so call it ourselves
                SEL old_sel = @selector(application:openURL:sourceApplication:annotation:);
                if ([self_ respondsToSelector:old_sel])
                {
                    IMP old_imp = [self_ methodForSelector:old_sel];
                    return ((BOOL(*)(id, SEL, UIApplication*, NSURL*, NSString*, id))(void*)old_imp)(
                        self_, old_sel, app, url, options[UIApplicationOpenURLOptionsSourceApplicationKey],
                        options[UIApplicationOpenURLOptionsAnnotationKey]);
                }
                return YES;
            };
        });

        SEL ua_sel = @selector(application:continueUserActivity:restorationHandler:);
        wrap_delegate_method(cls, ua_sel, "B@:@@@?", ^id(IMP original) {
            return ^BOOL(id self_, UIApplication* app, NSUserActivity* activity, void (^handler)(NSArray*)) {
                if ([activity.activityType isEqualToString:NSUserActivityTypeBrowsingWeb]) handle_incoming_link(activity.webpageURL);
                if (original)
                    return ((BOOL(*)(id, SEL, UIApplication*, NSUserActivity*, void (^)(NSArray*)))(void*)original)(self_, ua_sel, app, activity, handler);
                return YES;
            };
        });
    }
}

// ====================================================================================================================
// Adjust's delegate
// ====================================================================================================================

@interface GMAdjustDelegate : NSObject <AdjustDelegate>
@end

@implementation GMAdjustDelegate

- (void)adjustAttributionChanged:(ADJAttribution*)attribution
{
    if (attribution) deliver(L_ATTRIBUTION, attribution_struct(attribution), true);
}

- (void)adjustEventTrackingSucceeded:(ADJEventSuccess*)e
{
    StructStream s;
    s.add("success", true);
    s.add("event_token", str(e.eventToken));
    s.add("callback_id", str(e.callbackId));
    s.add("message", str(e.message));
    s.add("timestamp", str(e.timestamp));
    s.add("adid", str(e.adid));
    s.add("will_retry", false);
    s.add("json", json_text(e.jsonResponse));
    deliver(L_EVENT, std::move(s), false);
}

- (void)adjustEventTrackingFailed:(ADJEventFailure*)e
{
    StructStream s;
    s.add("success", false);
    s.add("event_token", str(e.eventToken));
    s.add("callback_id", str(e.callbackId));
    s.add("message", str(e.message));
    s.add("timestamp", str(e.timestamp));
    s.add("adid", str(e.adid));
    s.add("will_retry", (bool)e.willRetry);
    s.add("json", json_text(e.jsonResponse));
    deliver(L_EVENT, std::move(s), false);
}

- (void)adjustSessionTrackingSucceeded:(ADJSessionSuccess*)e
{
    StructStream s;
    s.add("success", true);
    s.add("message", str(e.message));
    s.add("timestamp", str(e.timestamp));
    s.add("adid", str(e.adid));
    s.add("will_retry", false);
    s.add("json", json_text(e.jsonResponse));
    deliver(L_SESSION, std::move(s), false);
}

- (void)adjustSessionTrackingFailed:(ADJSessionFailure*)e
{
    StructStream s;
    s.add("success", false);
    s.add("message", str(e.message));
    s.add("timestamp", str(e.timestamp));
    s.add("adid", str(e.adid));
    s.add("will_retry", (bool)e.willRetry);
    s.add("json", json_text(e.jsonResponse));
    deliver(L_SESSION, std::move(s), false);
}

- (BOOL)adjustDeferredDeeplinkReceived:(NSURL*)deeplink
{
    StructStream s;
    s.add("url", str(deeplink.absoluteString));
    deliver(L_DEFERRED, std::move(s), true);
    return g_launch_deferred ? YES : NO;
}

- (void)adjustSkanUpdatedWithConversionData:(NSDictionary<NSString*, NSString*>*)data
{
    auto field = [&](NSString* key) {
        id v = data[key];
        return [v isKindOfClass:[NSString class]] ? str(v) : (v ? str([v description]) : std::string());
    };
    StructStream s;
    s.add("conversion_value", field(@"conversion_value"));
    s.add("coarse_value", field(@"coarse_value"));
    s.add("lock_window", field(@"lock_window"));
    s.add("error", field(@"error"));
    deliver(L_SKAN, std::move(s), false);
}

- (void)adjustRemoteTriggerReceived:(ADJRemoteTrigger*)remoteTrigger
{
    StructStream s;
    s.add("label", str(remoteTrigger.label));
    s.add("payload", json_text(remoteTrigger.payload));
    deliver(L_REMOTE, std::move(s), false);
}

- (void)adjustThirdPartySharingSettingsChanged:(ADJThirdPartySharingResult*)result
{
    StructStream s;
    s.add("settings", str(result.thirdPartySharingSettingsJson));
    deliver(L_SHARING, std::move(s), true);
}

@end

static GMAdjustDelegate* g_delegate = nil;   // ADJConfig.delegate is weak: keep it alive here

// Hooks the app delegate as soon as the app finished launching, before any link reaches it
@interface GMAdjustLinkHook : NSObject
@end

@implementation GMAdjustLinkHook
+ (void)load
{
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification
                                                      object:nil
                                                       queue:nil
                                                  usingBlock:^(NSNotification* note) {
                                                      hook_app_delegate();
                                                      NSURL* url = note.userInfo[UIApplicationLaunchOptionsURLKey];
                                                      if (url) handle_incoming_link(url);
                                                  }];
}
@end

// ====================================================================================================================
// GMAdjust
// ====================================================================================================================

@implementation GMAdjust

// ------------------------------------------------------------------------------------------------ setup

- (bool)adjust_is_supported { return true; }

- (std::string)adjust_get_version { return "GMAdjust " GMADJUST_VERSION " (iOS)"; }

- (std::string)adjust_get_last_error { return gmadj::last_error(); }

- (AdjustStatus)adjust_init:(const AdjustConfig&)c
{
    const char* fn = "adjust_init";
    if (initialized()) return fail(AdjustStatus::AlreadyInitialized, fn, "Adjust is already initialized");
    if (c.app_token.empty()) return fail(AdjustStatus::InvalidArgument, fn, "app_token is empty");
    if (c.environment != 0 && c.environment != 1) return fail(AdjustStatus::InvalidArgument, fn, "environment must be an AdjustEnvironment");
    int level = c.log_level.value_or(-1);
    if (level < -1 || level > 6) return fail(AdjustStatus::InvalidArgument, fn, "log_level must be an AdjustLogLevel");
    int strategy = c.url_strategy.value_or(0);
    if (strategy < 0 || strategy > 6) return fail(AdjustStatus::InvalidArgument, fn, "url_strategy must be an AdjustUrlStrategy");

    NSString* env = c.environment == 1 ? ADJEnvironmentProduction : ADJEnvironmentSandbox;
    ADJConfig* cfg = [[ADJConfig alloc] initWithAppToken:ns(c.app_token) environment:env suppressLogLevel:(level == 6)];
    if (!cfg || ![cfg isValid]) return fail(AdjustStatus::InvalidArgument, fn, "Adjust refused the config (the app token must be 12 characters)");

    if (level >= 0)
    {
        static const ADJLogLevel map[] = { ADJLogLevelVerbose, ADJLogLevelDebug, ADJLogLevelInfo, ADJLogLevelWarn,
                                           ADJLogLevelError, ADJLogLevelAssert, ADJLogLevelSuppress };
        cfg.logLevel = map[level];
    }
    switch (strategy)
    {
        case 1: [cfg setUrlStrategy:@[ @"adjust.net.in", @"adjust.com" ] useSubdomains:YES isDataResidency:NO]; break;
        case 2: [cfg setUrlStrategy:@[ @"adjust.world", @"adjust.com" ] useSubdomains:YES isDataResidency:NO]; break;
        case 3: [cfg setUrlStrategy:@[ @"adjust.cn" ] useSubdomains:YES isDataResidency:NO]; break;
        case 4: [cfg setUrlStrategy:@[ @"eu.adjust.com" ] useSubdomains:YES isDataResidency:YES]; break;
        case 5: [cfg setUrlStrategy:@[ @"tr.adjust.com" ] useSubdomains:YES isDataResidency:YES]; break;
        case 6: [cfg setUrlStrategy:@[ @"us.adjust.com" ] useSubdomains:YES isDataResidency:YES]; break;
        default: break;
    }
    if (NSString* v = ns(c.default_tracker)) cfg.defaultTracker = v;
    if (NSString* v = ns(c.external_device_id)) cfg.externalDeviceId = v;
    if (c.send_in_background.value_or(false)) [cfg enableSendingInBackground];
    if (c.cost_data_in_attribution.value_or(false)) [cfg enableCostDataInAttribution];
    if (c.coppa_compliance.value_or(false)) [cfg enableCoppaCompliance];
    if (c.device_ids_reading_once.value_or(false)) [cfg enableDeviceIdsReadingOnce];
    if (c.first_session_delay.value_or(false)) [cfg enableFirstSessionDelay];
    if (c.event_deduplication_ids_max_size.value_or(0) > 0) cfg.eventDeduplicationIdsMaxSize = *c.event_deduplication_ids_max_size;
    if (c.disable_idfa_reading.value_or(false)) [cfg disableIdfaReading];
    if (c.disable_ad_services.value_or(false)) [cfg disableAdServices];
    if (c.disable_skan_attribution.value_or(false)) [cfg disableSkanAttribution];
    if (c.link_me.value_or(false)) [cfg enableLinkMe];
    if (c.att_consent_waiting_interval.value_or(0) > 0) cfg.attConsentWaitingInterval = (NSUInteger)*c.att_consent_waiting_interval;
    if (c.disable_att_usage.value_or(false)) [cfg disableAppTrackingTransparencyUsage];
    if (NSString* store = ns(c.store_name))
    {
        ADJStoreInfo* info = [[ADJStoreInfo alloc] initWithStoreName:store];
        if (NSString* app = ns(c.store_app_id)) [info setStoreAppId:app];
        if (info) cfg.storeInfo = info;
    }
    g_launch_deferred = c.launch_deferred_deeplink.value_or(true);
    g_process_deeplinks = c.process_deeplinks.value_or(true);

    if (!g_delegate) g_delegate = [GMAdjustDelegate new];
    cfg.delegate = g_delegate;

    @try
    {
        [Adjust initSdk:cfg];
    }
    @catch (NSException* e)
    {
        return fail(AdjustStatus::SdkError, fn, str(e.reason));
    }

    std::vector<NSURL*> links;
    {
        std::lock_guard<std::mutex> lock(g_lock);
        g_initialized = true;
        links.swap(g_links_before_init);
    }
    if (g_process_deeplinks)
        for (NSURL* url : links)
            if (ADJDeeplink* d = [[ADJDeeplink alloc] initWithDeeplink:url]) [Adjust processDeeplink:d];
    return ok();
}

- (bool)adjust_is_initialized { return initialized(); }

- (void)adjust_shutdown
{
    // Adjust keeps running (it has no public teardown): only drop what calls back into GML
    std::array<std::optional<GMFunction>, L_COUNT> old;
    {
        std::lock_guard<std::mutex> lock(g_lock);
        old.swap(g_listeners);
        for (auto& q : g_pending) q.clear();
    }
}

// ------------------------------------------------------------------------------------------------ listeners

- (AdjustStatus)adjust_set_attribution_listener:(GMFunction)callback { return set_listener(L_ATTRIBUTION, callback); }
- (AdjustStatus)adjust_set_event_listener:(GMFunction)callback { return set_listener(L_EVENT, callback); }
- (AdjustStatus)adjust_set_session_listener:(GMFunction)callback { return set_listener(L_SESSION, callback); }
- (AdjustStatus)adjust_set_deferred_deeplink_listener:(GMFunction)callback { return set_listener(L_DEFERRED, callback); }
- (AdjustStatus)adjust_set_deeplink_listener:(GMFunction)callback { return set_listener(L_DEEPLINK, callback); }
- (AdjustStatus)adjust_set_skan_listener:(GMFunction)callback { return set_listener(L_SKAN, callback); }
- (AdjustStatus)adjust_set_remote_trigger_listener:(GMFunction)callback { return set_listener(L_REMOTE, callback); }
- (AdjustStatus)adjust_set_third_party_sharing_listener:(GMFunction)callback { return set_listener(L_SHARING, callback); }

- (AdjustStatus)adjust_remove_listener:(AdjustListener)listener
{
    int kind = (int)listener;
    if (kind < 0 || kind >= L_COUNT) return fail(AdjustStatus::InvalidArgument, "adjust_remove_listener", "listener must be an AdjustListener");
    std::optional<GMFunction> old;
    {
        std::lock_guard<std::mutex> lock(g_lock);
        old.swap(g_listeners[kind]);
    }
    return ok();
}

// ------------------------------------------------------------------------------------------------ tracking

static ADJEvent* build_event(const char* fn, const AdjustEvent& e)
{
    if (e.event_token.empty()) { fail(AdjustStatus::InvalidArgument, fn, "event_token is empty"); return nil; }
    if (e.revenue && !ns(e.currency)) { fail(AdjustStatus::InvalidArgument, fn, "revenue needs a currency"); return nil; }
    if (!whole_groups(e.callback_params, 2) || !whole_groups(e.partner_params, 2))
    {
        fail(AdjustStatus::InvalidArgument, fn, "params must be [key, value, ...] pairs");
        return nil;
    }
    ADJEvent* ev = [[ADJEvent alloc] initWithEventToken:ns(e.event_token)];
    if (!ev) { fail(AdjustStatus::InvalidArgument, fn, "Adjust refused the event token"); return nil; }
    if (e.revenue) [ev setRevenue:*e.revenue currency:ns(e.currency)];
    if (NSString* v = ns(e.deduplication_id)) [ev setDeduplicationId:v];
    if (NSString* v = ns(e.callback_id)) [ev setCallbackId:v];
    if (NSString* v = ns(e.product_id)) [ev setProductId:v];
    if (NSString* v = ns(e.transaction_id)) [ev setTransactionId:v];
    if (e.callback_params)
        for (size_t i = 0; i + 1 < e.callback_params->size(); i += 2)
            [ev addCallbackParameter:ns((*e.callback_params)[i]) value:ns((*e.callback_params)[i + 1])];
    if (e.partner_params)
        for (size_t i = 0; i + 1 < e.partner_params->size(); i += 2)
            [ev addPartnerParameter:ns((*e.partner_params)[i]) value:ns((*e.partner_params)[i + 1])];
    return ev;
}

- (AdjustStatus)adjust_track_event:(const AdjustEvent&)event
{
    const char* fn = "adjust_track_event";
    if (!initialized()) return not_initialized(fn);
    ADJEvent* ev = build_event(fn, event);
    if (!ev) return AdjustStatus::InvalidArgument;
    [Adjust trackEvent:ev];
    return ok();
}

- (AdjustStatus)adjust_track_ad_revenue:(const AdjustAdRevenue&)a
{
    const char* fn = "adjust_track_ad_revenue";
    if (!initialized()) return not_initialized(fn);
    if (a.source.empty()) return fail(AdjustStatus::InvalidArgument, fn, "source is empty");
    if (a.revenue && !ns(a.currency)) return fail(AdjustStatus::InvalidArgument, fn, "revenue needs a currency");
    if (!whole_groups(a.callback_params, 2) || !whole_groups(a.partner_params, 2))
        return fail(AdjustStatus::InvalidArgument, fn, "params must be [key, value, ...] pairs");
    ADJAdRevenue* r = [[ADJAdRevenue alloc] initWithSource:ns(a.source)];
    if (!r) return fail(AdjustStatus::InvalidArgument, fn, "Adjust refused the source");
    if (a.revenue) [r setRevenue:*a.revenue currency:ns(a.currency)];
    if (a.ad_impressions_count) [r setAdImpressionsCount:*a.ad_impressions_count];
    if (NSString* v = ns(a.network)) [r setAdRevenueNetwork:v];
    if (NSString* v = ns(a.unit)) [r setAdRevenueUnit:v];
    if (NSString* v = ns(a.placement)) [r setAdRevenuePlacement:v];
    if (a.callback_params)
        for (size_t i = 0; i + 1 < a.callback_params->size(); i += 2)
            [r addCallbackParameter:ns((*a.callback_params)[i]) value:ns((*a.callback_params)[i + 1])];
    if (a.partner_params)
        for (size_t i = 0; i + 1 < a.partner_params->size(); i += 2)
            [r addPartnerParameter:ns((*a.partner_params)[i]) value:ns((*a.partner_params)[i + 1])];
    [Adjust trackAdRevenue:r];
    return ok();
}

- (AdjustStatus)adjust_track_subscription:(const AdjustSubscription&)s
{
    const char* fn = "adjust_track_subscription";
    if (!initialized()) return not_initialized(fn);
    if (s.currency.empty() || s.transaction_id.empty()) return fail(AdjustStatus::InvalidArgument, fn, "currency and transaction_id are required");
    if (!whole_groups(s.callback_params, 2) || !whole_groups(s.partner_params, 2))
        return fail(AdjustStatus::InvalidArgument, fn, "params must be [key, value, ...] pairs");
    NSDecimalNumber* price = [NSDecimalNumber decimalNumberWithDecimal:[@(s.price) decimalValue]];
    ADJAppStoreSubscription* sub = [[ADJAppStoreSubscription alloc] initWithPrice:price currency:ns(s.currency)
                                                                    transactionId:ns(s.transaction_id)];
    if (!sub) return fail(AdjustStatus::InvalidArgument, fn, "Adjust refused the subscription");
    if (s.purchase_time_ms) [sub setTransactionDate:[NSDate dateWithTimeIntervalSince1970:*s.purchase_time_ms / 1000.0]];
    if (NSString* v = ns(s.sales_region)) [sub setSalesRegion:v];
    if (s.callback_params)
        for (size_t i = 0; i + 1 < s.callback_params->size(); i += 2)
            [sub addCallbackParameter:ns((*s.callback_params)[i]) value:ns((*s.callback_params)[i + 1])];
    if (s.partner_params)
        for (size_t i = 0; i + 1 < s.partner_params->size(); i += 2)
            [sub addPartnerParameter:ns((*s.partner_params)[i]) value:ns((*s.partner_params)[i + 1])];
    [Adjust trackAppStoreSubscription:sub];
    return ok();
}

- (AdjustStatus)adjust_verify_purchase:(const AdjustPurchase&)p callback:(GMFunction)callback
{
    const char* fn = "adjust_verify_purchase";
    if (!initialized()) return not_initialized_cb(fn, callback, x_verify);
    if (p.product_id.empty()) return fail_cb(AdjustStatus::InvalidArgument, fn, "product_id is empty", callback, x_verify);
    NSString* tx = ns(p.transaction_id);
    if (!tx) return fail_cb(AdjustStatus::InvalidArgument, fn, "transaction_id is required on iOS", callback, x_verify);
    ADJAppStorePurchase* purchase = [[ADJAppStorePurchase alloc] initWithTransactionId:tx productId:ns(p.product_id)];
    if (!purchase) return fail_cb(AdjustStatus::InvalidArgument, fn, "Adjust refused the purchase", callback, x_verify);
    GMFunction cb = callback;
    [Adjust verifyAppStorePurchase:purchase withCompletionHandler:^(ADJPurchaseVerificationResult* v) {
        StructStream r = gmadj::ok_result();
        add_verification(r, v);
        cb.call(r);
    }];
    return ok();
}

- (AdjustStatus)adjust_verify_and_track_purchase:(const AdjustEvent&)e callback:(GMFunction)callback
{
    const char* fn = "adjust_verify_and_track_purchase";
    if (!initialized()) return not_initialized_cb(fn, callback, x_verify);
    ADJEvent* ev = build_event(fn, e);
    if (!ev)
    {
        StructStream r = gmadj::make_result((std::int32_t)AdjustStatus::InvalidArgument, gmadj::last_error());
        x_verify(r);
        callback.call(r);
        return AdjustStatus::InvalidArgument;
    }
    if (!ns(e.product_id) || !ns(e.transaction_id))
        return fail_cb(AdjustStatus::InvalidArgument, fn, "the event needs product_id and transaction_id on iOS", callback, x_verify);
    GMFunction cb = callback;
    [Adjust verifyAndTrackAppStorePurchase:ev withCompletionHandler:^(ADJPurchaseVerificationResult* v) {
        StructStream r = gmadj::ok_result();
        add_verification(r, v);
        cb.call(r);
    }];
    return ok();
}

// Global parameters: Adjust keeps them before initSdk too
- (AdjustStatus)adjust_add_global_callback_parameter:(std::string_view)key value:(std::string_view)value
{
    if (key.empty()) return fail(AdjustStatus::InvalidArgument, "adjust_add_global_callback_parameter", "key is empty");
    [Adjust addGlobalCallbackParameter:ns(value) forKey:ns(key)];
    return ok();
}

- (AdjustStatus)adjust_remove_global_callback_parameter:(std::string_view)key
{
    if (key.empty()) return fail(AdjustStatus::InvalidArgument, "adjust_remove_global_callback_parameter", "key is empty");
    [Adjust removeGlobalCallbackParameterForKey:ns(key)];
    return ok();
}

- (AdjustStatus)adjust_remove_global_callback_parameters
{
    [Adjust removeGlobalCallbackParameters];
    return ok();
}

- (AdjustStatus)adjust_add_global_partner_parameter:(std::string_view)key value:(std::string_view)value
{
    if (key.empty()) return fail(AdjustStatus::InvalidArgument, "adjust_add_global_partner_parameter", "key is empty");
    [Adjust addGlobalPartnerParameter:ns(value) forKey:ns(key)];
    return ok();
}

- (AdjustStatus)adjust_remove_global_partner_parameter:(std::string_view)key
{
    if (key.empty()) return fail(AdjustStatus::InvalidArgument, "adjust_remove_global_partner_parameter", "key is empty");
    [Adjust removeGlobalPartnerParameterForKey:ns(key)];
    return ok();
}

- (AdjustStatus)adjust_remove_global_partner_parameters
{
    [Adjust removeGlobalPartnerParameters];
    return ok();
}

// ------------------------------------------------------------------------------------------------ state, privacy

// Adjust remembers these before initSdk too
- (AdjustStatus)adjust_enable { [Adjust enable]; return ok(); }
- (AdjustStatus)adjust_disable { [Adjust disable]; return ok(); }
- (AdjustStatus)adjust_switch_to_offline_mode { [Adjust switchToOfflineMode]; return ok(); }
- (AdjustStatus)adjust_switch_back_to_online_mode { [Adjust switchBackToOnlineMode]; return ok(); }
- (AdjustStatus)adjust_gdpr_forget_me { [Adjust gdprForgetMe]; return ok(); }

- (AdjustStatus)adjust_is_enabled:(GMFunction)callback
{
    const char* fn = "adjust_is_enabled";
    if (!initialized()) return not_initialized_cb(fn, callback, [](StructStream& r) { r.add("enabled", false); });
    GMFunction cb = callback;
    [Adjust isEnabledWithCompletionHandler:^(BOOL enabled) {
        StructStream r = gmadj::ok_result();
        r.add("enabled", (bool)enabled);
        cb.call(r);
    }];
    return ok();
}

- (AdjustStatus)adjust_track_third_party_sharing:(const AdjustThirdPartySharing&)s
{
    const char* fn = "adjust_track_third_party_sharing";
    if (!whole_groups(s.granular_options, 3) || !whole_groups(s.partner_sharing_settings, 3))
        return fail(AdjustStatus::InvalidArgument, fn, "granular_options / partner_sharing_settings must be [partner, key, value, ...] triples");
    NSNumber* enabled = s.enabled ? @(*s.enabled) : nil;
    ADJThirdPartySharing* t = [[ADJThirdPartySharing alloc] initWithIsEnabled:enabled];
    if (s.granular_options)
        for (size_t i = 0; i + 2 < s.granular_options->size(); i += 3)
            [t addGranularOption:ns((*s.granular_options)[i]) key:ns((*s.granular_options)[i + 1]) value:ns((*s.granular_options)[i + 2])];
    if (s.partner_sharing_settings)
    {
        const auto& p = *s.partner_sharing_settings;
        for (size_t i = 0; i + 2 < p.size(); i += 3)
        {
            const std::string& v = p[i + 2];
            bool on = v == "true" || v == "TRUE" || v == "True" || v == "1";
            bool off = v == "false" || v == "FALSE" || v == "False" || v == "0";
            if (!on && !off) return fail(AdjustStatus::InvalidArgument, fn, "partner_sharing_settings values must be \"true\" or \"false\"");
            [t addPartnerSharingSetting:ns(p[i]) key:ns(p[i + 1]) value:on];
        }
    }
    [Adjust trackThirdPartySharing:t];
    return ok();
}

- (AdjustStatus)adjust_set_google_dma_consent:(bool)eea ad_personalization:(bool)ad_personalization ad_user_data:(bool)ad_user_data
{
    ADJThirdPartySharing* t = [[ADJThirdPartySharing alloc] initWithIsEnabled:nil];
    [t addGranularOption:@"google_dma" key:@"eea" value:eea ? @"1" : @"0"];
    [t addGranularOption:@"google_dma" key:@"ad_personalization" value:ad_personalization ? @"1" : @"0"];
    [t addGranularOption:@"google_dma" key:@"ad_user_data" value:ad_user_data ? @"1" : @"0"];
    [Adjust trackThirdPartySharing:t];
    return ok();
}

- (AdjustStatus)adjust_track_measurement_consent:(bool)enabled
{
    [Adjust trackMeasurementConsent:enabled ? YES : NO];
    return ok();
}

- (AdjustStatus)adjust_set_push_token:(std::string_view)token
{
    if (token.empty()) return fail(AdjustStatus::InvalidArgument, "adjust_set_push_token", "token is empty");
    [Adjust setPushTokenAsString:ns(token)];
    return ok();
}

- (AdjustStatus)adjust_set_referrer:(std::string_view)referrer
{
    if (referrer.empty()) return fail(AdjustStatus::InvalidArgument, "adjust_set_referrer", "referrer is empty");
    return fail(AdjustStatus::NotSupported, "adjust_set_referrer", "install referrers are Android / HTML5 only");
}

- (AdjustStatus)adjust_end_first_session_delay
{
    if (!initialized()) return not_initialized("adjust_end_first_session_delay");
    [Adjust endFirstSessionDelay];
    return ok();
}

- (AdjustStatus)adjust_set_coppa_compliance_in_delay:(bool)enabled
{
    if (!initialized()) return not_initialized("adjust_set_coppa_compliance_in_delay");
    if (enabled) [Adjust enableCoppaComplianceInDelay]; else [Adjust disableCoppaComplianceInDelay];
    return ok();
}

- (AdjustStatus)adjust_set_play_store_kids_compliance_in_delay:(bool)enabled
{
    return fail(AdjustStatus::NotSupported, "adjust_set_play_store_kids_compliance_in_delay", "Google Play only");
}

- (AdjustStatus)adjust_set_external_device_id_in_delay:(std::string_view)external_device_id
{
    if (!initialized()) return not_initialized("adjust_set_external_device_id_in_delay");
    [Adjust setExternalDeviceIdInDelay:ns(external_device_id)];
    return ok();
}

// ------------------------------------------------------------------------------------------------ deep links

static NSURL* url_of(std::string_view s)
{
    if (s.empty()) return nil;
    NSURL* u = [NSURL URLWithString:ns(s)];
    return (u && u.scheme.length) ? u : nil;
}

- (AdjustStatus)adjust_process_deeplink:(std::string_view)url referrer:(std::string_view)referrer
{
    const char* fn = "adjust_process_deeplink";
    NSURL* u = url_of(url);
    if (!u) return fail(AdjustStatus::InvalidArgument, fn, "url is not a URL (it needs a scheme)");
    ADJDeeplink* d = [[ADJDeeplink alloc] initWithDeeplink:u];
    if (!d) return fail(AdjustStatus::InvalidArgument, fn, "Adjust refused the link");
    if (NSURL* r = url_of(referrer)) [d setReferrer:r];
    [Adjust processDeeplink:d];
    return ok();
}

- (AdjustStatus)adjust_process_and_resolve_deeplink:(std::string_view)url callback:(GMFunction)callback
{
    const char* fn = "adjust_process_and_resolve_deeplink";
    NSURL* u = url_of(url);
    if (!u) return fail_cb(AdjustStatus::InvalidArgument, fn, "url is not a URL (it needs a scheme)", callback, x_url);
    if (!initialized()) return not_initialized_cb(fn, callback, x_url);
    ADJDeeplink* d = [[ADJDeeplink alloc] initWithDeeplink:u];
    if (!d) return fail_cb(AdjustStatus::InvalidArgument, fn, "Adjust refused the link", callback, x_url);
    GMFunction cb = callback;
    [Adjust processAndResolveDeeplink:d withCompletionHandler:^(NSString* resolved) {
        StructStream r = gmadj::ok_result();
        r.add("url", str(resolved));
        cb.call(r);
    }];
    return ok();
}

- (AdjustStatus)adjust_get_last_deeplink:(GMFunction)callback
{
    GMFunction cb = callback;
    [Adjust lastDeeplinkWithCompletionHandler:^(NSURL* link) {
        StructStream r = gmadj::ok_result();
        r.add("url", str(link.absoluteString));
        cb.call(r);
    }];
    return ok();
}

// ------------------------------------------------------------------------------------------------ ids

- (AdjustStatus)adjust_get_adid:(GMFunction)callback
{
    const char* fn = "adjust_get_adid";
    if (!initialized()) return not_initialized_cb(fn, callback, [](StructStream& r) { r.add("adid", std::string()); });
    GMFunction cb = callback;
    [Adjust adidWithTimeout:kGetterTimeoutMs completionHandler:^(NSString* adid) {
        StructStream r = gmadj::ok_result();
        r.add("adid", str(adid));
        cb.call(r);
    }];
    return ok();
}

- (AdjustStatus)adjust_get_attribution:(GMFunction)callback
{
    const char* fn = "adjust_get_attribution";
    if (!initialized()) return not_initialized_cb(fn, callback, [](StructStream& r) { gmadj::add_undefined(r, "attribution"); });
    GMFunction cb = callback;
    [Adjust attributionWithTimeout:kGetterTimeoutMs completionHandler:^(ADJAttribution* a) {
        StructStream r = gmadj::ok_result();
        if (a) r.addKeyValue("attribution", attribution_struct(a));
        else gmadj::add_undefined(r, "attribution");
        cb.call(r);
    }];
    return ok();
}

- (AdjustStatus)adjust_get_advertising_id:(GMFunction)callback
{
    GMFunction cb = callback;
    [Adjust idfaWithCompletionHandler:^(NSString* idfa) {
        StructStream r = gmadj::ok_result();
        r.add("advertising_id", str(idfa));
        cb.call(r);
    }];
    return ok();
}

- (AdjustStatus)adjust_get_vendor_id:(GMFunction)callback
{
    GMFunction cb = callback;
    [Adjust idfvWithCompletionHandler:^(NSString* idfv) {
        StructStream r = gmadj::ok_result();
        r.add("vendor_id", str(idfv));
        cb.call(r);
    }];
    return ok();
}

- (AdjustStatus)adjust_get_sdk_version:(GMFunction)callback
{
    GMFunction cb = callback;
    [Adjust sdkVersionWithCompletionHandler:^(NSString* v) {
        StructStream r = gmadj::ok_result();
        r.add("sdk_version", str(v));
        cb.call(r);
    }];
    return ok();
}

// ------------------------------------------------------------------------------------------------ ATT, SKAdNetwork

- (AdjustStatus)adjust_request_tracking_authorization:(GMFunction)callback
{
    const char* fn = "adjust_request_tracking_authorization";
    auto x_status = [](std::int32_t v) { return [v](StructStream& r) { r.add("att_status", v); }; };
    if (@available(iOS 14, *)) {}
    else return fail_cb(AdjustStatus::NotSupported, fn, "App Tracking Transparency needs iOS 14", callback, x_status(-1));
    bool busy;
    {
        std::lock_guard<std::mutex> lock(g_lock);
        busy = g_att_running;
        if (!busy) g_att_running = true;
    }
    if (busy) return fail_cb(AdjustStatus::Busy, fn, "the tracking prompt is already showing", callback, x_status(-1));
    GMFunction cb = callback;
    // Apple shows nothing while the app is not active: Adjust asks when called; the game calls this from play
    [Adjust requestAppTrackingAuthorizationWithCompletionHandler:^(NSUInteger status) {
        {
            std::lock_guard<std::mutex> lock(g_lock);
            g_att_running = false;
        }
        StructStream r = gmadj::ok_result();
        r.add("att_status", (std::int32_t)status);
        cb.call(r);
    }];
    return ok();
}

- (AdjustAttStatus)adjust_get_tracking_authorization_status
{
    int v = [Adjust appTrackingAuthorizationStatus];
    return (v >= 0 && v <= 3) ? (AdjustAttStatus)v : AdjustAttStatus::Unavailable;
}

- (AdjustStatus)adjust_update_skan_conversion_value:(std::int32_t)conversion_value
                                       coarse_value:(std::string_view)coarse_value
                                        lock_window:(bool)lock_window
                                           callback:(GMFunction)callback
{
    const char* fn = "adjust_update_skan_conversion_value";
    if (conversion_value < 0 || conversion_value > 63)
        return fail_cb(AdjustStatus::InvalidArgument, fn, "conversion_value must be 0-63", callback, x_none);
    if (!coarse_value.empty() && coarse_value != "low" && coarse_value != "medium" && coarse_value != "high")
        return fail_cb(AdjustStatus::InvalidArgument, fn, "coarse_value must be \"low\", \"medium\", \"high\" or \"\"", callback, x_none);
    GMFunction cb = callback;
    [Adjust updateSkanConversionValue:conversion_value
                          coarseValue:coarse_value.empty() ? nil : ns(coarse_value)
                           lockWindow:@(lock_window)
                withCompletionHandler:^(NSError* error) {
                    if (error)
                    {
                        std::string what = std::string(fn) + ": " + str(error.localizedDescription);
                        gmadj::set_last_error(what);
                        cb.call(gmadj::make_result(gmadj::kSdkError, what));
                    }
                    else
                    {
                        cb.call(gmadj::ok_result());
                    }
                }];
    return ok();
}

@end
