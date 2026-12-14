// GMAdjust helpers (hand-written; extgen does not touch this file).

/// @desc Turns a struct into the flat [key, value, key, value, ...] array that AdjustEvent / AdjustAdRevenue /
///       AdjustSubscription .callback_params and .partner_params take. Values become strings. Keys are sorted, so
///       the same struct always gives the same array.
/// @param {Struct} _params e.g. { level: 3, mode: "hard" }
/// @returns {Array<String>}
function adjust_params(_params)
{
    var _out = [];
    if (!is_struct(_params)) return _out;
    var _names = struct_get_names(_params);
    array_sort(_names, true);
    var _n = array_length(_names);
    for (var _i = 0; _i < _n; _i++)
    {
        var _value = _params[$ _names[_i]];
        array_push(_out, string(_names[_i]), is_string(_value) ? _value : string(_value));
    }
    return _out;
}

/// @desc An AdjustConfig filled from the extension options: the app token of this platform (AppTokenAndroid,
///       AppTokenIOS or AppTokenWeb) and the environment (the Production option; off = sandbox). Change any other
///       field before passing it to adjust_init. The token is "" when the option for this platform is empty.
/// @returns {Struct.AdjustConfig}
function adjust_config_from_options()
{
    var _option = "AppTokenAndroid";
    if (os_browser != browser_not_a_browser) _option = "AppTokenWeb";   // check first: os_type is the host OS in a browser
    else if (os_type == os_ios || os_type == os_tvos) _option = "AppTokenIOS";
    var _token = extension_get_option_value("GMAdjust", _option);
    var _production = extension_get_option_value("GMAdjust", "Production");
    if (is_string(_production)) _production = (string_lower(_production) == "true" || _production == "1");

    var _config = new AdjustConfig();
    _config.app_token = is_string(_token) ? string_trim(_token) : "";
    _config.environment = (_production == true) ? AdjustEnvironment.Production : AdjustEnvironment.Sandbox;
    return _config;
}

/// @desc The name of an AdjustStatus value, for logs.
/// @param {Real} _status
/// @returns {String}
function adjust_status_name(_status)
{
    switch (_status)
    {
        case AdjustStatus.Ok: return "Ok";
        case AdjustStatus.NotInitialized: return "NotInitialized";
        case AdjustStatus.NotSupported: return "NotSupported";
        case AdjustStatus.InvalidArgument: return "InvalidArgument";
        case AdjustStatus.AlreadyInitialized: return "AlreadyInitialized";
        case AdjustStatus.NoActivity: return "NoActivity";
        case AdjustStatus.Busy: return "Busy";
        case AdjustStatus.SdkError: return "SdkError";
    }
    return "AdjustStatus(" + string(_status) + ")";
}
