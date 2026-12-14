// GMAdjust demo helpers

// The Autotest configuration (Igor --config=Autotest) runs the checks at start-up
#macro GMADJ_AUTOTEST false
#macro Autotest:GMADJ_AUTOTEST true

// Not a real app token: Adjust's sandbox answers it with an error, which is all the autotest needs. Put your own
// tokens in the extension options (GMAdjust > AppToken*) to see real attribution.
#macro GMADJ_PLACEHOLDER_TOKEN "abcdefghijkl"
// A made-up event token, as the dashboard shows them (6 characters)
#macro GMADJ_DEMO_EVENT "abc123"

/// @returns {String} "Android", "iOS", "HTML5", "Windows", "macOS", "Linux"
function adj_platform()
{
    if (os_browser != browser_not_a_browser) return "HTML5";
    switch (os_type)
    {
        case os_android: return "Android";
        case os_ios: return "iOS";
        case os_tvos: return "tvOS";
        case os_windows: return "Windows";
        case os_macosx: return "macOS";
        case os_linux: return "Linux";
    }
    return "os " + string(os_type);
}

/// @returns {Bool} true where GMAdjust talks to an Adjust SDK
function adj_platform_supported()
{
    var _p = adj_platform();
    return _p == "Android" || _p == "iOS" || _p == "HTML5";
}

/// @returns {Bool} true on Android and iOS (the full native SDK)
function adj_platform_mobile()
{
    var _p = adj_platform();
    return _p == "Android" || _p == "iOS";
}

/// @desc A short text for a callback result struct
function adj_describe(_r)
{
    if (!is_struct(_r)) return string(_r);
    var _s = "";
    var _names = struct_get_names(_r);
    array_sort(_names, true);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _v = _r[$ _names[_i]];
        if (_names[_i] == "json" && is_string(_v) && string_length(_v) > 60) _v = string_copy(_v, 1, 60) + "...";
        _s += (_i > 0 ? " " : "") + _names[_i] + "=" + (is_struct(_v) ? "{" + adj_describe(_v) + "}" : string(_v));
    }
    return _s;
}
