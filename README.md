# GMAdjust

[Adjust](https://www.adjust.com) mobile attribution for GameMaker: installs, sessions, events and revenue, ad
revenue, purchase verification, attribution and deep links (deferred too), App Tracking Transparency and SKAdNetwork /
AdAttributionKit on iOS, and consent (third-party sharing, measurement consent, Google DMA). One GML API (`adjust_*`)
on every platform; every result comes back through a callback on the game thread.

| Platform | Adjust SDK | Built | Autotest (placeholder token, sandbox) |
|---|---|---|---|
| Android | adjust-android **5.8.1** (Gradle) + Play install referrer, ads identifier, app set id | Autotest APK (Igor + Gradle, debug key); Adjust's SDK and `GMAdjust` are in `classes.dex` | **70 passed**, 1 skipped on an Android 15 arm64 emulator (2026-12-11); no real phone yet |
| iOS | Adjust **5.8.2** (`pod 'Adjust'`, module `AdjustSdk`) | xcframework (device + simulator), 0 warnings; the demo app builds for the simulator with Adjust linked (no CocoaPods on the Mac: `tools/mac/adj_ios_sim.sh` links the static xcframework by hand) | not run: the app installs and launches on the iOS 27.2 simulator but writes no log; the sibling extensions traced the same symptom to GameMaker 2024.14 lacking UIScene support |
| HTML5 | Adjust Web SDK **5.8.4** (loaded from Adjust's CDN at `adjust_init`) | yes | **70 passed**, 2 skipped (headless Edge) |
| Windows, macOS | desktop stub: same argument checks, then `NotSupported` | DLL, universal dylib | **69 passed**, 1 skipped on each |
| Linux | desktop stub | not built | not run |

What "verified" means here, exactly: see [TESTING.md](TESTING.md). Nothing has run against a real Adjust app yet: that
needs your app token (and a device for Android / iOS).

## When to use it

**A good choice for:**

- Phone games that pay for ads and already have an Adjust account to see which campaign brought each player.
- Checking purchases, ad income and links that open the game with one set of functions on Android and iOS.

**Better with something else:**

- Teams still choosing a service: Adjust opens accounts only on request, and GMAppsFlyer has been tested with real servers on Android.
- Learning how players play: use GMGameAnalytics. Attribution, finding which ad brought a player, only pays off when you buy ads.
- Computer games: every call answers NotSupported, and on the web Adjust offers fewer functions than on phones.

## Quick start

1. Put the extension in your game (the `GMAdjust` extension, the `ExtensionCore` extension, and the scripts
   `GMAdjust_API`, `GMAdjust_Tools`, `GMAdjust_web`, `ExtensionCore_api`, `ExtensionCore_exports`).
2. In the extension options, set **AppTokenAndroid / AppTokenIOS / AppTokenWeb** (12 characters each, from the Adjust
   dashboard) and leave **Production** off while testing.
3. iOS: set the **ATTUsageDescription** text (shown in the tracking prompt). Android: nothing else is needed.
4. In the first object of your first room:

```gml
// Listeners first: Adjust can call back during init. Bind them to a struct, not an instance.
adjust_set_attribution_listener(function(_a) { show_debug_message("network: " + _a.network + ", campaign: " + _a.campaign); });
adjust_set_deferred_deeplink_listener(function(_r) { show_debug_message("deferred link: " + _r.url); });

var _config = adjust_config_from_options();          // token for this platform + Production option
_config.log_level = AdjustLogLevel.Verbose;            // sandbox only
var _status = adjust_init(_config);
if (_status != AdjustStatus.Ok) show_debug_message("Adjust: " + adjust_get_last_error());
```

Events and revenue:

```gml
var _e = new AdjustEvent();
_e.event_token = "abc123";                             // from the dashboard
_e.revenue = 1.99; _e.currency = "EUR";
_e.deduplication_id = order_id;                        // Adjust drops a second event with the same id
_e.callback_params = adjust_params({ level: 3, mode: "hard" });
adjust_track_event(_e);
```

Results of one-shot calls come in one callback, called exactly once, with `success`, `status` (`AdjustStatus`) and
`error_message`, plus the call's own fields:

```gml
adjust_get_adid(function(_r) { if (_r.success) adid = _r.adid; });
adjust_get_attribution(function(_r) { if (_r.success && _r.attribution != undefined) show_debug_message(_r.attribution.tracker_name); });
```

## The API

Every function returns an `AdjustStatus` right away (`Ok`, `NotInitialized`, `NotSupported`, `InvalidArgument`,
`AlreadyInitialized`, `NoActivity`, `Busy`, `SdkError`); `adjust_get_last_error()` says why it was not `Ok`.

| Group | Functions |
|---|---|
| Setup | `adjust_init(AdjustConfig)`, `adjust_is_initialized`, `adjust_is_supported`, `adjust_get_version`, `adjust_get_last_error`, `adjust_shutdown` |
| Listeners (called every time) | `adjust_set_attribution_listener`, `_event_listener`, `_session_listener`, `_deferred_deeplink_listener`, `_deeplink_listener`, `_skan_listener`, `_remote_trigger_listener`, `_third_party_sharing_listener`, `adjust_remove_listener(AdjustListener)` |
| Tracking | `adjust_track_event(AdjustEvent)`, `adjust_track_ad_revenue(AdjustAdRevenue)`, `adjust_track_subscription(AdjustSubscription)`, `adjust_verify_purchase(AdjustPurchase, cb)`, `adjust_verify_and_track_purchase(AdjustEvent, cb)` |
| Global parameters | `adjust_add_global_callback_parameter`, `adjust_remove_global_callback_parameter(s)`, the same for `partner` |
| State and privacy | `adjust_enable`, `adjust_disable`, `adjust_is_enabled(cb)`, `adjust_switch_to_offline_mode`, `adjust_switch_back_to_online_mode`, `adjust_gdpr_forget_me` |
| Consent | `adjust_track_third_party_sharing(AdjustThirdPartySharing)`, `adjust_set_google_dma_consent(eea, ad_personalization, ad_user_data)`, `adjust_track_measurement_consent(bool)` |
| First-session delay | `adjust_end_first_session_delay`, `adjust_set_coppa_compliance_in_delay`, `adjust_set_play_store_kids_compliance_in_delay`, `adjust_set_external_device_id_in_delay` |
| Push and referrer | `adjust_set_push_token`, `adjust_set_referrer` (Android, HTML5) |
| Deep links | `adjust_process_deeplink(url, referrer)`, `adjust_process_and_resolve_deeplink(url, cb)`, `adjust_get_last_deeplink(cb)` |
| Ids | `adjust_get_adid`, `adjust_get_attribution`, `adjust_get_advertising_id` (IDFA / GAID), `adjust_get_vendor_id` (IDFV / Amazon ad id / web_uuid), `adjust_get_sdk_version` |
| iOS | `adjust_request_tracking_authorization(cb)`, `adjust_get_tracking_authorization_status()`, `adjust_update_skan_conversion_value(value, coarse, lock_window, cb)` |
| Helpers (`GMAdjust_Tools`) | `adjust_params(struct)` → `[key, value, ...]`, `adjust_config_from_options()`, `adjust_status_name(status)` |

Each argument, field and callback payload is documented in `spec.gmidl` and in the generated `GMAdjust_API` script.
Params are flat arrays: `callback_params = ["key", "value", ...]`; granular options and partner sharing settings are
triples: `["google_dma", "eea", "1", ...]`.

### Rules that hold everywhere

- **Callbacks are the queue.** There is nothing to poll. One-shot callbacks run exactly once, also on failure, also on
  platforms without Adjust. Getters wait at most 10 s (`SdkError` after that).
- **Listeners keep what arrives before you set them** (attribution, deferred link and sharing: the latest; events and
  sessions: up to 32) and deliver it when you set the listener.
- **Calls before `adjust_init`.** Consent, enable / disable, offline, global parameters, push token, GDPR and deep links
  are kept by Adjust and applied when it starts. Tracking and getters answer `NotInitialized`.
- **Deep links that open the app** are passed to Adjust by GMAdjust itself (Android intents, iOS `openURL` and
  universal links), so attribution of reattribution links works without code. Turn it off with
  `AdjustConfig.process_deeplinks = false`. Set the URL scheme and App Links / associated domain in the extension
  options (**EnableUrlScheme / UrlScheme**, **EnableAppLinks / AppLinkDomain**).

### HTML5

The Web SDK is loaded from `https://cdn.adjust.com/adjust-5.8.4.min.js` at `adjust_init` (pinned: change the URL in
`GMAdjust.js`, or set `window.GMADJUST_WEB_SDK_URL` before the game starts; a page that already loaded `window.Adjust`
is used as it is). It has fewer features than the native SDKs:

- **Works:** init (environment, log level, default tracker, external device id, dedup list size, URL strategy and data
  residency), events (revenue, dedup id, callback / partner params), the attribution listener and `adjust_get_attribution`
  / `adjust_get_adid`, `adjust_get_vendor_id` (Adjust's `web_uuid`), global parameters, offline mode, enable /
  disable (`restart` / `stop`), GDPR forget me, third-party sharing and Google DMA, `adjust_set_referrer`.
- **The event listener** reports `trackEvent`'s result. The Web SDK holds events until a session succeeds.
- **`NotSupported`** (wrong arguments still answer `InvalidArgument` first, as on every platform)**:** ad revenue, subscriptions, purchase verification, measurement consent, push token, the
  first-session delay, deep link processing (the SDK reads the page URL itself), the advertising id, ATT / SKAN, and the
  session, deeplink, SKAN, remote trigger and sharing listeners.
- The Web SDK can't send "sharing unchanged": a sharing call without `enabled` (Google DMA too) sends the last state
  GMAdjust sent (on by default).
- Ad blockers often block `cdn.adjust.com`: `adjust_init` still answers `Ok`, the next calls fail with `SdkError`, and
  `adjust_get_last_error()` says the SDK did not load.

## Building

Made with extgen (YoYo's extension generator); edit only `spec.gmidl` and `source/src/`, and regenerate:

| What | How |
|---|---|
| GML wrappers, C++ / Java / ObjC glue | Mac: `extgen --config config.json` in `extensions/GMAdjust/source`, then `perl tools/patch_extcore_web.pl source/GMAdjust_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml` (extgen rewrites that file) |
| Windows DLL | Windows: `tools/windows/adj_build.ps1` (CMake preset `win-x64-release`) |
| macOS dylib | `cmake --preset macos-release && cmake --build --preset macos-release` |
| iOS xcframework | `tools/mac/fetch_adjust_ios.sh` (headers only; the game links the pod), then preset `ios-xcframework-release`, target `package_ios_xcframework` |
| Android | nothing to build: `AndroidSource/Java/GMAdjust.java` compiles with the game. Demo APK: `tools/build_android.ps1 -Config Autotest` |
| Demo project files | `python tools/gen_demo_yy.py source/GMAdjust_gml` (resources are written by hand, never with gm-cli resourcetool) |

Autotests (`Autotest` configuration): `tools/windows/adj_task.ps1` (Windows PC), `tools/mac/adj_run_mac.sh` (Mac),
`tools/web/run_web.sh` (HTML5, laptop), `tools/mac/adj_ios_sim.sh` (iOS simulator build).

The HTML5 build needs two fixes for extgen's ExtensionCore: `tools/patch_extcore_web.pl` (callback handles) and the
`GMAdjust_web` script (dispatcher + buffer sizes). Both come from GMSensors.

**Never tried with a real Adjust account.** Adjust opens accounts only on request, so no app token of ours has
reached its dashboard.

## Support

GMAdjust is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## License

GMAdjust: free to use, also in games you sell. Your game's credits must say "Uses GMAdjust by Kaguva Games". See [LICENSE](LICENSE).
The Adjust SDKs are Adjust's, under their MIT licenses; they are fetched by Gradle,
CocoaPods and the browser, never bundled here.
