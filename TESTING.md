# Testing GMAdjust

## What the autotest covers (no Adjust account needed)

The demo's **Autotest** configuration runs `obj_adj_tests` at start-up with a placeholder app token
(`abcdefghijkl`) in **sandbox**. Adjust's servers reject that token ("failed to get app token"), which is enough to
check everything GMAdjust itself does:

- every function's return status on this platform, and the argument checks (empty tokens, bad enums, odd params,
  revenue without a currency, SKAN values out of 0-63, ...);
- calls before `adjust_init` (kept or `NotInitialized`), a second `adjust_init`;
- every one-shot callback runs **exactly once** (15 of them, several in flight at the same time), with the documented
  fields, also when the call fails;
- disable / enable as seen by `adjust_is_enabled`, offline mode, global parameters, consent calls, deep link calls;
- listeners set before init, removed at the end.

Results: screen, debug output (`GMADJ: ...`) and `gmadjust_autotest_log.txt` in the save folder.

| Where | Command | Last result |
|---|---|---|
| Windows (windowspc) | `powershell -ExecutionPolicy Bypass -File tools\windows\adj_build.ps1`, then `tools\windows\adj_task.ps1` | 69 passed, 0 failed, 1 skipped (2026-12-09) |
| macOS (macmini) | `bash tools/mac/adj_run_mac.sh` | 69 passed, 0 failed, 1 skipped (2026-12-09) |
| HTML5 (laptop, headless Edge) | `bash tools/web/run_web.sh` | 70 passed, 0 failed, 2 skipped (2026-12-11); the Web SDK really loaded from cdn.adjust.com and talked to Adjust's sandbox |
| iOS simulator (macmini) | `bash tools/mac/adj_ios_sim.sh` | builds and links Adjust (56 Adjust classes in the binary); installs and launches on iOS 27.2 but never writes its log (the known GameMaker 2024.14 / UIScene trap) |
| Android | `tools\build_android.ps1 -Config Autotest`, then on macmini `bash ~/tools/emu_run.sh <apk> 120` (or `adb install -r <apk>`) | 70 passed, 0 failed, 1 skipped (2026-12-11, Android 15 arm64 emulator); not run on a real phone |

Skipped on purpose: the ATT prompt (it waits for a person) and, on HTML5, the event listener's answer (the Web SDK
holds events until a session succeeds, and the placeholder token never gets one).

## Real checks: needs your Adjust app and a device

Use a **sandbox** app token (Adjust dashboard > your app > app token) and a test device registered in Adjust's
Testing Console (dashboard > Testing Console; add the device by its advertising id or ADID). Put the token in the
extension options (AppTokenAndroid / AppTokenIOS / AppTokenWeb), keep **Production** off, and build the demo
(**Default** configuration): every result shows in its log on the right.

Never ship with sandbox on, and never test with the production token: sandbox data is kept apart and can be wiped.

### 1. Install and session (Android, iOS, HTML5)

1. Forget the device in the Testing Console (or uninstall the app) so the next start is a fresh install.
2. Start the demo. Expect `SESSION: success=1` (Android / iOS) and, within seconds, `ATTRIBUTION: network=Organic`.
3. Testing Console: the device shows an install and a session.

### 2. Events and revenue

1. Create an event in the dashboard; put its token in `GMADJ_DEMO_EVENT` (scripts/scr_adj_demo).
2. **Track event** → `EVENT: success=1 event_token=...`. **Track revenue 0.99 EUR** twice quickly: the second one has a
   new dedup id, so both count; send the same id twice in your game and Adjust keeps one.
3. Dashboard (sandbox): the event and the revenue show up (it can take some minutes).

### 3. Attribution and deep links

1. Make a tracker link in the dashboard (Campaign Lab). Set **EnableUrlScheme** and **UrlScheme** in the extension
   options, and the link's deep link to `<scheme>://test`.
2. Uninstall, open the tracker link on the device, install the demo build, start it.
   Expect `ATTRIBUTION: tracker_name=<your link>` and `DEFERRED: url=<scheme>://test`.
3. With the app installed, open the link again: `DEEPLINK: url=...` (reattribution).
4. Universal links / App Links: set **EnableAppLinks** + **AppLinkDomain** (your `*.go.link` domain from the
   dashboard), then repeat.

### 4. iOS: ATT and SKAdNetwork

1. Set **ATTUsageDescription**. Fresh install. **Ask for tracking** → the system prompt; answer it.
   Expect `ATT: att_status=3` (allowed) or `2` (denied), and `adjust_get_advertising_id` to give the IDFA only when allowed.
2. `adjust_update_skan_conversion_value(5, "low", false, cb)` → `success=1` on iOS 16.1+.

### 5. Purchases and ad revenue (Android, iOS)

- Ad revenue: **Track ad revenue** → in the dashboard under ad revenue (needs ad revenue enabled for the app).
- Purchase verification needs a real store purchase (Google Play test track / App Store sandbox) and Adjust's
  purchase verification enabled: pass the order id / transaction id and product id in `AdjustPurchase` and expect
  `verification_status="success"`.

### 6. Consent and privacy

- **Consent: DMA all yes** → Testing Console shows a third-party sharing package with `google_dma`.
- **Disable / enable** → `ENABLED?: enabled=0`, then `1`.
- `adjust_gdpr_forget_me()` stops Adjust for good on that device (only a reinstall undoes it): test it last.

### What to send back

The demo log (screen or `GMADJ:` lines from logcat / Xcode console), and which steps did not match.
