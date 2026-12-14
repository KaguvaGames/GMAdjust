/// The demo: starts Adjust from the extension options (or the placeholder token in sandbox) and offers a button per
/// feature. Every result goes to the log on the right and to the debug output ("GMADJ: ..." lines).
display_set_gui_size(1280, 720);
if (GMADJ_AUTOTEST) { room_goto(rm_adj_tests); instance_destroy(); exit; }

lines = [];
log = function(_s)
{
    show_debug_message("GMADJ: " + _s);
    array_push(lines, _s);
    if (array_length(lines) > 26) array_delete(lines, 0, 1);
};
// A callback that logs what it got
logger = function(_tag)
{
    return method({ tag: _tag, owner: other }, function(_r) { owner.log(tag + ": " + adj_describe(_r)); });
};
status = function(_tag, _s) { log(_tag + " -> " + adjust_status_name(_s) + (_s == AdjustStatus.Ok ? "" : " (" + adjust_get_last_error() + ")")); };

log(adjust_get_version() ?? "GMAdjust is not loaded on this platform");
log("platform " + adj_platform() + ", supported " + string(adjust_is_supported()));

// Listeners first: Adjust may call back during init
status("attribution listener", adjust_set_attribution_listener(logger("ATTRIBUTION")));
status("event listener", adjust_set_event_listener(logger("EVENT")));
status("session listener", adjust_set_session_listener(logger("SESSION")));
status("deferred deeplink listener", adjust_set_deferred_deeplink_listener(logger("DEFERRED")));
status("deeplink listener", adjust_set_deeplink_listener(logger("DEEPLINK")));
status("skan listener", adjust_set_skan_listener(logger("SKAN")));

var _config = adjust_config_from_options();
if (_config.app_token == "")
{
    _config.app_token = GMADJ_PLACEHOLDER_TOKEN;
    _config.environment = AdjustEnvironment.Sandbox;
    log("no app token in the extension options: using a placeholder in sandbox (Adjust will reject it)");
}
_config.log_level = AdjustLogLevel.Verbose;
status("adjust_init (" + (_config.environment == AdjustEnvironment.Production ? "production" : "sandbox") + ")", adjust_init(_config));

offline = false;
enabled = true;
buttons = [
    { text: "Track event", run: function()
        {
            var _e = new AdjustEvent();
            _e.event_token = GMADJ_DEMO_EVENT;
            _e.callback_params = adjust_params({ level: 3, mode: "demo" });
            status("track_event", adjust_track_event(_e));
        } },
    { text: "Track revenue 0.99 EUR", run: function()
        {
            var _e = new AdjustEvent();
            _e.event_token = GMADJ_DEMO_EVENT;
            _e.revenue = 0.99;
            _e.currency = "EUR";
            _e.deduplication_id = "demo-" + string(current_time);
            status("track_event (revenue)", adjust_track_event(_e));
        } },
    { text: "Track ad revenue", run: function()
        {
            var _a = new AdjustAdRevenue();
            _a.source = "applovin_max_sdk";
            _a.revenue = 0.002;
            _a.currency = "USD";
            _a.network = "demo";
            status("track_ad_revenue", adjust_track_ad_revenue(_a));
        } },
    { text: "Get ADID", run: function() { status("get_adid", adjust_get_adid(logger("ADID"))); } },
    { text: "Get attribution", run: function() { status("get_attribution", adjust_get_attribution(logger("ATTRIBUTION?"))); } },
    { text: "Get advertising id", run: function() { status("get_advertising_id", adjust_get_advertising_id(logger("AD ID"))); } },
    { text: "Get vendor id", run: function() { status("get_vendor_id", adjust_get_vendor_id(logger("VENDOR ID"))); } },
    { text: "SDK version", run: function() { status("get_sdk_version", adjust_get_sdk_version(logger("SDK"))); } },
    { text: "Ask for tracking (iOS ATT)", run: function() { status("request_tracking_authorization", adjust_request_tracking_authorization(logger("ATT"))); } },
    { text: "Consent: DMA all yes", run: function() { status("set_google_dma_consent", adjust_set_google_dma_consent(true, true, true)); } },
    { text: "Consent: measurement on", run: function() { status("track_measurement_consent", adjust_track_measurement_consent(true)); } },
    { text: "Offline / online", run: function()
        {
            offline = !offline;
            status(offline ? "switch_to_offline_mode" : "switch_back_to_online_mode",
                   offline ? adjust_switch_to_offline_mode() : adjust_switch_back_to_online_mode());
        } },
    { text: "Disable / enable", run: function()
        {
            enabled = !enabled;
            status(enabled ? "enable" : "disable", enabled ? adjust_enable() : adjust_disable());
            adjust_is_enabled(logger("ENABLED?"));
        } },
    { text: "Last deep link", run: function() { status("get_last_deeplink", adjust_get_last_deeplink(logger("LAST LINK"))); } },
];
// The functions run with the demo as self
for (var _i = 0; _i < array_length(buttons); _i++) buttons[_i].run = method(self, buttons[_i].run);
