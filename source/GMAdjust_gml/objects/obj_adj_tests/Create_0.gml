/// Autotest: checks every GMAdjust function on whatever this platform has, with a placeholder app token in sandbox
/// (Adjust's servers reject it; nothing here needs a real token). Results go to the screen, to the debug output
/// ("GMADJ: ..." lines) and to gmadjust_autotest_log.txt in the save folder. The Autotest configuration runs it at
/// start-up, then ends the game on desktop.
#macro ADJ_LOG_FILE "gmadjust_autotest_log.txt"

passed = 0; failed = 0; skipped = 0;
lines = [];
done = false;
step_index = 0;
step_frames = 0;
started_at = current_time;

if (file_exists(ADJ_LOG_FILE)) file_delete(ADJ_LOG_FILE);

log = function(_s)
{
    show_debug_message("GMADJ: " + _s);
    array_push(lines, _s);
    if (array_length(lines) > 400) array_delete(lines, 0, 1);
    var _f = file_text_open_append(ADJ_LOG_FILE);
    if (_f >= 0) { file_text_write_string(_f, _s); file_text_writeln(_f); file_text_close(_f); }
};
check = function(_ok, _what)
{
    if (_ok) passed++; else failed++;
    log((_ok ? "PASS " : "FAIL ") + _what);
    return _ok;
};
skip = function(_what) { skipped++; log("SKIP " + _what); };

platform = adj_platform();
supported = adj_platform_supported();     // an Adjust SDK is behind the calls
mobile = adj_platform_mobile();           // the full native SDK
web = platform == "HTML5";
ios = platform == "iOS";

// What we expect from a call that works on `_where` ("all" = Android, iOS, HTML5; "mobile" = Android, iOS)
expect = function(_where) { return (_where == "mobile" ? mobile : supported) ? AdjustStatus.Ok : AdjustStatus.NotSupported; };
expect_status = function(_got, _want, _what)
{
    return check(_got == _want, _what + " -> " + adjust_status_name(_got) + " (want " + adjust_status_name(_want) + ")"
        + (_got == _want ? "" : " last error: " + adjust_get_last_error()));
};

// One-shot callbacks: every one must be called exactly once. calls[$ name] = { n, last }
calls = {};
once = function(_name)
{
    var _slot = { n: 0, last: undefined };
    calls[$ _name] = _slot;
    return method(_slot, function(_r) { n++; last = _r; });
};
slot = function(_name) { return calls[$ _name]; };
// The listeners: every payload they got
heard = { attribution: [], event: [], session: [] };
listener_into = function(_array) { return method({ a: _array }, function(_r) { array_push(a, _r); }); };

event_ok = function()
{
    var _e = new AdjustEvent();
    _e.event_token = GMADJ_DEMO_EVENT;
    return _e;
};

// ---------------------------------------------------------------------------------------------------------------------
// The steps: each runs every frame until it returns true. step_frames counts the frames of the current step.
// ---------------------------------------------------------------------------------------------------------------------
steps = [];

// 1. library
array_push(steps, function()
{
    log("platform " + platform + ", os_type " + string(os_type) + ", browser " + string(os_browser));
    var _v = adjust_get_version();
    if (!check(is_string(_v), "adjust_get_version returns a string")) { log("the extension is not loaded here: stopping"); step_index = 999; return true; }
    log("version: " + _v);
    check(string_pos("GMAdjust 1.0.0", _v) == 1, "version starts with GMAdjust 1.0.0");
    check(bool(adjust_is_supported()) == supported, "adjust_is_supported is " + string(supported));
    check(is_string(adjust_get_last_error()), "adjust_get_last_error returns a string");
    check(!adjust_is_initialized(), "not initialized at start");
    var _att = adjust_get_tracking_authorization_status();
    if (ios) check(_att >= AdjustAttStatus.NotDetermined && _att <= AdjustAttStatus.Authorized, "ATT status is 0-3 on iOS (" + string(_att) + ")");
    else check(_att == AdjustAttStatus.Unavailable, "ATT status is Unavailable off iOS (" + string(_att) + ")");
    return true;
});

// 2. before adjust_init
array_push(steps, function()
{
    if (step_frames == 0)
    {
        expect_status(adjust_track_event(event_ok()), supported ? AdjustStatus.NotInitialized : AdjustStatus.NotSupported, "track_event before init");
        adjust_get_adid(once("pre_adid"));
        adjust_is_enabled(once("pre_enabled"));
        adjust_get_sdk_version(once("pre_sdk"));
        // listeners may be set before init (Adjust can call back during init)
        expect_status(adjust_set_attribution_listener(listener_into(heard.attribution)), expect("all"), "set_attribution_listener before init");
        expect_status(adjust_set_event_listener(listener_into(heard.event)), expect("all"), "set_event_listener before init");
        expect_status(adjust_set_session_listener(listener_into(heard.session)), expect("mobile"), "set_session_listener before init");
        // calls Adjust keeps until it starts
        expect_status(adjust_add_global_callback_parameter("gm_test", "1"), expect("all"), "add_global_callback_parameter before init");
        return false;
    }
    if (step_frames < 20) return false;
    var _a = slot("pre_adid"), _e = slot("pre_enabled"), _s = slot("pre_sdk");
    var _want = supported ? AdjustStatus.NotInitialized : AdjustStatus.NotSupported;
    check(_a.n == 1 && _a.last.status == _want && _a.last.adid == "", "get_adid before init: once, " + adjust_status_name(_want) + " (" + adj_describe(_a.last) + ")");
    check(_e.n == 1 && _e.last.status == _want && _e.last.enabled == false, "is_enabled before init: once, " + adjust_status_name(_want));
    if (supported) check(_s.n == 1 && _s.last.success && _s.last.sdk_version != "", "get_sdk_version works before init (" + adj_describe(_s.last) + ")");
    else check(_s.n == 1 && _s.last.status == AdjustStatus.NotSupported && !_s.last.success, "get_sdk_version: once, NotSupported");
    return true;
});

// 3. bad arguments
array_push(steps, function()
{
    if (step_frames == 0)
    {
        var _c = new AdjustConfig();
        _c.app_token = ""; _c.environment = AdjustEnvironment.Sandbox;
        expect_status(adjust_init(_c), AdjustStatus.InvalidArgument, "init with an empty token");
        _c.app_token = GMADJ_PLACEHOLDER_TOKEN; _c.environment = 7;
        expect_status(adjust_init(_c), AdjustStatus.InvalidArgument, "init with environment 7");
        check(string_length(adjust_get_last_error()) > 0, "last_error says why (" + adjust_get_last_error() + ")");
        _c.environment = AdjustEnvironment.Sandbox; _c.log_level = 42;
        expect_status(adjust_init(_c), AdjustStatus.InvalidArgument, "init with log_level 42");
        check(!adjust_is_initialized(), "still not initialized after bad configs");
        expect_status(adjust_remove_listener(99), AdjustStatus.InvalidArgument, "remove_listener(99)");
        expect_status(adjust_add_global_partner_parameter("", "x"), AdjustStatus.InvalidArgument, "add_global_partner_parameter with an empty key");
        expect_status(adjust_process_deeplink("", ""), AdjustStatus.InvalidArgument, "process_deeplink with an empty url");
        adjust_update_skan_conversion_value(70, "low", false, once("skan_bad"));
        var _p = new AdjustPurchase(); _p.product_id = "";
        adjust_verify_purchase(_p, once("verify_bad"));
        return false;
    }
    if (step_frames < 20) return false;
    var _k = slot("skan_bad"), _v = slot("verify_bad");
    // arguments are checked before "not supported here", on every platform
    check(_k.n == 1 && _k.last.status == AdjustStatus.InvalidArgument, "skan value 70: once, InvalidArgument (" + adj_describe(_k.last) + ")");
    check(_v.n == 1 && !_v.last.success && _v.last.verification_status == "not_verified",
          "verify_purchase with no product: once, fails (" + adj_describe(_v.last) + ")");
    return true;
});

// 4. adjust_init with the placeholder token
array_push(steps, function()
{
    if (step_frames == 0)
    {
        var _c = new AdjustConfig();
        _c.app_token = GMADJ_PLACEHOLDER_TOKEN;
        _c.environment = AdjustEnvironment.Sandbox;
        _c.log_level = AdjustLogLevel.Verbose;
        _c.event_deduplication_ids_max_size = 20;
        _c.send_in_background = false;
        expect_status(adjust_init(_c), expect("all"), "init (placeholder token, sandbox)");
        check(bool(adjust_is_initialized()) == supported, "is_initialized is " + string(supported));
        expect_status(adjust_init(_c), supported ? AdjustStatus.AlreadyInitialized : AdjustStatus.NotSupported, "a second init");
        return false;
    }
    return step_frames >= 30;   // let the SDK start
});

// 5. events and revenue
array_push(steps, function()
{
    var _e = event_ok();
    _e.revenue = 0.99; _e.currency = "EUR"; _e.deduplication_id = "gmadj-autotest-" + string(current_time);
    _e.callback_id = "cb-1";
    _e.callback_params = adjust_params({ level: 3, mode: "test" });
    _e.partner_params = ["partner", "x"];
    expect_status(adjust_track_event(_e), expect("all"), "track_event with revenue, dedup id and params");
    var _bad = event_ok(); _bad.revenue = 1;
    expect_status(adjust_track_event(_bad), AdjustStatus.InvalidArgument, "track_event: revenue without a currency");
    _bad = event_ok(); _bad.callback_params = ["odd"];
    expect_status(adjust_track_event(_bad), AdjustStatus.InvalidArgument, "track_event: odd callback_params");
    _bad = event_ok(); _bad.event_token = "";
    expect_status(adjust_track_event(_bad), AdjustStatus.InvalidArgument, "track_event: empty token");
    check(array_equals(adjust_params({ b: 2, a: "x" }), ["a", "x", "b", "2"]), "adjust_params sorts keys and makes strings");

    var _ad = new AdjustAdRevenue();
    _ad.source = "applovin_max_sdk"; _ad.revenue = 0.002; _ad.currency = "USD"; _ad.ad_impressions_count = 1;
    _ad.network = "test"; _ad.unit = "unit"; _ad.placement = "menu";
    expect_status(adjust_track_ad_revenue(_ad), expect("mobile"), "track_ad_revenue");
    _ad.source = "";
    expect_status(adjust_track_ad_revenue(_ad), AdjustStatus.InvalidArgument, "track_ad_revenue: empty source");

    var _sub = new AdjustSubscription();
    _sub.price = 4.99; _sub.currency = "USD"; _sub.transaction_id = "GPA.0000-0000-0000-00000";
    _sub.product_id = "sub_monthly"; _sub.signature = "sig"; _sub.purchase_token = "token"; _sub.purchase_time_ms = 1700000000000;
    expect_status(adjust_track_subscription(_sub), expect("mobile"), "track_subscription");
    _sub.currency = "";
    expect_status(adjust_track_subscription(_sub), AdjustStatus.InvalidArgument, "track_subscription: no currency");
    return true;
});

// 6. global parameters
array_push(steps, function()
{
    expect_status(adjust_add_global_callback_parameter("user_kind", "tester"), expect("all"), "add_global_callback_parameter");
    expect_status(adjust_remove_global_callback_parameter("user_kind"), expect("all"), "remove_global_callback_parameter");
    expect_status(adjust_remove_global_callback_parameters(), expect("all"), "remove_global_callback_parameters");
    expect_status(adjust_add_global_partner_parameter("p", "1"), expect("all"), "add_global_partner_parameter");
    expect_status(adjust_remove_global_partner_parameter("p"), expect("all"), "remove_global_partner_parameter");
    expect_status(adjust_remove_global_partner_parameters(), expect("all"), "remove_global_partner_parameters");
    expect_status(adjust_remove_global_callback_parameter(""), AdjustStatus.InvalidArgument, "remove_global_callback_parameter with an empty key");
    return true;
});

// 7. offline, disable / enable
array_push(steps, function()
{
    if (step_frames == 0)
    {
        expect_status(adjust_switch_to_offline_mode(), expect("all"), "switch_to_offline_mode");
        expect_status(adjust_switch_back_to_online_mode(), expect("all"), "switch_back_to_online_mode");
        expect_status(adjust_disable(), expect("all"), "disable");
        adjust_is_enabled(once("enabled_off"));
        return false;
    }
    if (step_frames == 60)
    {
        expect_status(adjust_enable(), expect("all"), "enable");
        adjust_is_enabled(once("enabled_on"));
        return false;
    }
    if (step_frames < 120) return false;
    var _off = slot("enabled_off"), _on = slot("enabled_on");
    if (supported)
    {
        check(_off.n == 1 && _off.last.success && _off.last.enabled == false, "is_enabled after disable: false (" + adj_describe(_off.last) + ")");
        check(_on.n == 1 && _on.last.success && _on.last.enabled == true, "is_enabled after enable: true (" + adj_describe(_on.last) + ")");
    }
    else
    {
        check(_off.n == 1 && _off.last.status == AdjustStatus.NotSupported, "is_enabled: once, NotSupported");
        check(_on.n == 1 && _on.last.status == AdjustStatus.NotSupported, "is_enabled again: once, NotSupported");
    }
    return true;
});

// 8. consent and privacy (no gdpr_forget_me: it would stop the SDK for the rest of the run)
array_push(steps, function()
{
    expect_status(adjust_set_google_dma_consent(true, false, true), expect("all"), "set_google_dma_consent");
    var _t = new AdjustThirdPartySharing();
    _t.enabled = true;
    _t.granular_options = ["google_dma", "eea", "1"];
    _t.partner_sharing_settings = ["google_ads", "install", "true"];
    expect_status(adjust_track_third_party_sharing(_t), expect("all"), "track_third_party_sharing");
    _t.granular_options = ["google_dma", "eea"];
    expect_status(adjust_track_third_party_sharing(_t), AdjustStatus.InvalidArgument, "track_third_party_sharing: not triples");
    expect_status(adjust_track_measurement_consent(true), expect("mobile"), "track_measurement_consent");
    expect_status(adjust_set_push_token("gmadjust-autotest-token"), expect("mobile"), "set_push_token");
    expect_status(adjust_set_push_token(""), AdjustStatus.InvalidArgument, "set_push_token with an empty token");
    return true;
});

// 9. deep links
array_push(steps, function()
{
    if (step_frames == 0)
    {
        expect_status(adjust_process_deeplink("gmadjustdemo://open?adj_t=abc123", ""), expect("mobile"), "process_deeplink");
        adjust_process_and_resolve_deeplink("gmadjustdemo://open?item=7", once("resolve"));
        adjust_get_last_deeplink(once("last_link"));
        return false;
    }
    var _r = slot("resolve"), _l = slot("last_link");
    if ((_r.n == 0 || _l.n == 0) && step_frames < 12 * game_get_speed(gamespeed_fps)) return false;
    if (mobile)
    {
        check(_r.n == 1 && _r.last.success && string_pos("gmadjustdemo://", _r.last.url) == 1, "process_and_resolve_deeplink: once, a url (" + adj_describe(_r.last) + ")");
        check(_l.n == 1 && _l.last.success && is_string(_l.last.url), "get_last_deeplink: once (" + adj_describe(_l.last) + ")");
    }
    else
    {
        check(_r.n == 1 && _r.last.status == AdjustStatus.NotSupported, "process_and_resolve_deeplink: once, NotSupported");
        check(_l.n == 1 && _l.last.status == AdjustStatus.NotSupported, "get_last_deeplink: once, NotSupported");
    }
    return true;
});

// 10. ids and attribution (the placeholder token gets no attribution: ok or a timeout error, once either way)
array_push(steps, function()
{
    if (step_frames == 0)
    {
        expect_status(adjust_get_adid(once("adid")), expect("all"), "get_adid");
        expect_status(adjust_get_attribution(once("attribution")), expect("all"), "get_attribution");
        adjust_get_advertising_id(once("ad_id"));
        adjust_get_vendor_id(once("vendor_id"));
        adjust_get_sdk_version(once("sdk"));
        return false;
    }
    var _names = ["adid", "attribution", "ad_id", "vendor_id", "sdk"];
    var _all = true;
    for (var _i = 0; _i < array_length(_names); _i++) _all &= slot(_names[_i]).n > 0;
    if (!_all && step_frames < 15 * game_get_speed(gamespeed_fps)) return false;
    log("waited " + string(step_frames) + " frames for the getters");
    var _a = slot("adid"), _t = slot("attribution"), _d = slot("ad_id"), _v = slot("vendor_id"), _s = slot("sdk");
    for (var _j = 0; _j < array_length(_names); _j++) log("got " + _names[_j] + ": " + adj_describe(slot(_names[_j]).last));
    if (supported)
    {
        check(_a.n == 1 && (_a.last.status == AdjustStatus.Ok || _a.last.status == AdjustStatus.SdkError) && is_string(_a.last.adid), "get_adid: once, Ok or SdkError");
        check(_t.n == 1 && (_t.last.status == AdjustStatus.Ok || _t.last.status == AdjustStatus.SdkError), "get_attribution: once, Ok or SdkError");
        check(_t.last.attribution == undefined || is_struct(_t.last.attribution), "attribution is a struct or undefined");
        check(_s.n == 1 && _s.last.success && string_length(_s.last.sdk_version) > 0, "get_sdk_version: " + adj_describe(_s.last));
    }
    else
    {
        check(_a.n == 1 && _a.last.status == AdjustStatus.NotSupported, "get_adid: once, NotSupported");
        check(_t.n == 1 && _t.last.status == AdjustStatus.NotSupported, "get_attribution: once, NotSupported");
        check(_s.n == 1 && _s.last.status == AdjustStatus.NotSupported, "get_sdk_version: once, NotSupported");
    }
    if (mobile) check(_d.n == 1 && _d.last.success && is_string(_d.last.advertising_id), "get_advertising_id: once, Ok (" + adj_describe(_d.last) + ")");
    else check(_d.n == 1 && _d.last.status == AdjustStatus.NotSupported && _d.last.advertising_id == "", "get_advertising_id: once, NotSupported");
    if (ios) check(_v.n == 1 && _v.last.success && string_length(_v.last.vendor_id) > 0, "get_vendor_id (IDFV): " + adj_describe(_v.last));
    else if (supported) check(_v.n == 1 && is_string(_v.last.vendor_id), "get_vendor_id: once (" + adj_describe(_v.last) + ")");
    else check(_v.n == 1 && _v.last.status == AdjustStatus.NotSupported, "get_vendor_id: once, NotSupported");
    return true;
});

// 11. iOS only: SKAdNetwork (no ATT prompt here: it would wait for a person)
array_push(steps, function()
{
    if (step_frames == 0)
    {
        adjust_update_skan_conversion_value(1, "low", false, once("skan"));
        return false;
    }
    var _k = slot("skan");
    if (_k.n == 0 && step_frames < 10 * game_get_speed(gamespeed_fps)) return false;
    if (ios) check(_k.n == 1 && (_k.last.success || _k.last.status == AdjustStatus.SdkError), "update_skan_conversion_value: once (" + adj_describe(_k.last) + ")");
    else check(_k.n == 1 && _k.last.status == AdjustStatus.NotSupported, "update_skan_conversion_value: once, NotSupported");
    if (!ios) skip("ATT prompt: iOS only, and it needs a person to answer");
    else skip("ATT prompt: needs a person to answer (see TESTING.md)");
    return true;
});

// 12. listeners off, then every one-shot callback once (wait so a late second call would show)
array_push(steps, function()
{
    if (step_frames == 0)
    {
        expect_status(adjust_remove_listener(AdjustListener.Attribution), expect("all"), "remove_listener(Attribution)");
        expect_status(adjust_remove_listener(AdjustListener.Event), expect("all"), "remove_listener(Event)");
        return false;
    }
    if (step_frames < 2 * game_get_speed(gamespeed_fps)) return false;
    var _names = struct_get_names(calls);
    array_sort(_names, true);
    var _bad = "";
    for (var _i = 0; _i < array_length(_names); _i++) if (calls[$ _names[_i]].n != 1) _bad += " " + _names[_i] + "=" + string(calls[$ _names[_i]].n);
    check(_bad == "", "every one of " + string(array_length(_names)) + " one-shot callbacks ran exactly once" + _bad);
    log("listeners heard: attribution " + string(array_length(heard.attribution)) + ", event " + string(array_length(heard.event))
        + ", session " + string(array_length(heard.session)));
    for (var _j = 0; _j < array_length(heard.event); _j++) log("event payload: " + adj_describe(heard.event[_j]));
    for (var _k = 0; _k < array_length(heard.session); _k++) log("session payload: " + adj_describe(heard.session[_k]));
    // The Web SDK holds events until a session succeeds, which the placeholder token never gets
    if (web) skip("HTML5: event listener result (needs a real app token: the Web SDK holds events until a session succeeds)");
    return true;
});
