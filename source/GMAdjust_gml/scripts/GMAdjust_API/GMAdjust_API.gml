// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum AdjustStatus
{
    Ok = 0,
    NotInitialized = -1,
    NotSupported = -2,
    InvalidArgument = -3,
    AlreadyInitialized = -4,
    NoActivity = -5,
    Busy = -6,
    SdkError = -100
}

enum AdjustEnvironment
{
    Sandbox = 0,
    Production = 1
}

enum AdjustLogLevel
{
    Verbose = 0,
    Debug = 1,
    Info = 2,
    Warn = 3,
    Error = 4,
    Assert = 5,
    Suppress = 6
}

enum AdjustUrlStrategy
{
    Default = 0,
    India = 1,
    China = 2,
    Cn = 3,
    DataResidencyEU = 4,
    DataResidencyTR = 5,
    DataResidencyUS = 6
}

enum AdjustAttStatus
{
    Unavailable = -1,
    NotDetermined = 0,
    Restricted = 1,
    Denied = 2,
    Authorized = 3
}

enum AdjustListener
{
    Attribution = 0,
    Event = 1,
    Session = 2,
    DeferredDeeplink = 3,
    Deeplink = 4,
    Skan = 5,
    RemoteTrigger = 6,
    ThirdPartySharing = 7
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.AdjustConfig}
 */
function AdjustConfig() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3206467688;

    self.app_token = undefined;
    self.environment = undefined;
    self.log_level = undefined;
    self.url_strategy = undefined;
    self.default_tracker = undefined;
    self.external_device_id = undefined;
    self.send_in_background = undefined;
    self.cost_data_in_attribution = undefined;
    self.coppa_compliance = undefined;
    self.play_store_kids_compliance = undefined;
    self.device_ids_reading_once = undefined;
    self.first_session_delay = undefined;
    self.event_deduplication_ids_max_size = undefined;
    self.launch_deferred_deeplink = undefined;
    self.process_deeplinks = undefined;
    self.store_name = undefined;
    self.store_app_id = undefined;
    self.fb_app_id = undefined;
    self.preinstall_tracking = undefined;
    self.disable_idfa_reading = undefined;
    self.disable_ad_services = undefined;
    self.disable_skan_attribution = undefined;
    self.link_me = undefined;
    self.att_consent_waiting_interval = undefined;
    self.disable_att_usage = undefined;

}

/**
 * @returns {Struct.AdjustEvent}
 */
function AdjustEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3325046698;

    self.event_token = undefined;
    self.revenue = undefined;
    self.currency = undefined;
    self.deduplication_id = undefined;
    self.callback_id = undefined;
    self.product_id = undefined;
    self.transaction_id = undefined;
    self.purchase_token = undefined;
    self.callback_params = undefined;
    self.partner_params = undefined;

}

/**
 * @returns {Struct.AdjustAdRevenue}
 */
function AdjustAdRevenue() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2284451145;

    self.source = undefined;
    self.revenue = undefined;
    self.currency = undefined;
    self.ad_impressions_count = undefined;
    self.network = undefined;
    self.unit = undefined;
    self.placement = undefined;
    self.callback_params = undefined;
    self.partner_params = undefined;

}

/**
 * @returns {Struct.AdjustThirdPartySharing}
 */
function AdjustThirdPartySharing() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1328035919;

    self.enabled = undefined;
    self.granular_options = undefined;
    self.partner_sharing_settings = undefined;

}

/**
 * @returns {Struct.AdjustPurchase}
 */
function AdjustPurchase() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2875438565;

    self.product_id = undefined;
    self.transaction_id = undefined;
    self.purchase_token = undefined;

}

/**
 * @returns {Struct.AdjustSubscription}
 */
function AdjustSubscription() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1886869907;

    self.price = undefined;
    self.currency = undefined;
    self.transaction_id = undefined;
    self.product_id = undefined;
    self.signature = undefined;
    self.purchase_token = undefined;
    self.purchase_time_ms = undefined;
    self.sales_region = undefined;
    self.callback_params = undefined;
    self.partner_params = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __AdjustConfig_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AdjustConfig} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AdjustConfig_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: app_token, type: String
        if (!is_string(self.app_token)) show_error($"{_where} :: self.app_token expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.app_token));
        buffer_write(_buffer, buffer_string, self.app_token);

        // field: environment, type: Int32
        if (!is_numeric(self.environment)) show_error($"{_where} :: self.environment expected number", true);
        buffer_write(_buffer, buffer_s32, self.environment);

        // field: log_level, type: optional<Int32>
        if (is_undefined(self.log_level))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.log_level)) show_error($"{_where} :: self.log_level expected number", true);
            buffer_write(_buffer, buffer_s32, self.log_level);
        }

        // field: url_strategy, type: optional<Int32>
        if (is_undefined(self.url_strategy))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.url_strategy)) show_error($"{_where} :: self.url_strategy expected number", true);
            buffer_write(_buffer, buffer_s32, self.url_strategy);
        }

        // field: default_tracker, type: optional<String>
        if (is_undefined(self.default_tracker))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.default_tracker)) show_error($"{_where} :: self.default_tracker expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.default_tracker));
            buffer_write(_buffer, buffer_string, self.default_tracker);
        }

        // field: external_device_id, type: optional<String>
        if (is_undefined(self.external_device_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.external_device_id)) show_error($"{_where} :: self.external_device_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.external_device_id));
            buffer_write(_buffer, buffer_string, self.external_device_id);
        }

        // field: send_in_background, type: optional<Bool>
        if (is_undefined(self.send_in_background))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.send_in_background)) show_error($"{_where} :: self.send_in_background expected bool", true);
            buffer_write(_buffer, buffer_bool, self.send_in_background);
        }

        // field: cost_data_in_attribution, type: optional<Bool>
        if (is_undefined(self.cost_data_in_attribution))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.cost_data_in_attribution)) show_error($"{_where} :: self.cost_data_in_attribution expected bool", true);
            buffer_write(_buffer, buffer_bool, self.cost_data_in_attribution);
        }

        // field: coppa_compliance, type: optional<Bool>
        if (is_undefined(self.coppa_compliance))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.coppa_compliance)) show_error($"{_where} :: self.coppa_compliance expected bool", true);
            buffer_write(_buffer, buffer_bool, self.coppa_compliance);
        }

        // field: play_store_kids_compliance, type: optional<Bool>
        if (is_undefined(self.play_store_kids_compliance))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.play_store_kids_compliance)) show_error($"{_where} :: self.play_store_kids_compliance expected bool", true);
            buffer_write(_buffer, buffer_bool, self.play_store_kids_compliance);
        }

        // field: device_ids_reading_once, type: optional<Bool>
        if (is_undefined(self.device_ids_reading_once))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.device_ids_reading_once)) show_error($"{_where} :: self.device_ids_reading_once expected bool", true);
            buffer_write(_buffer, buffer_bool, self.device_ids_reading_once);
        }

        // field: first_session_delay, type: optional<Bool>
        if (is_undefined(self.first_session_delay))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.first_session_delay)) show_error($"{_where} :: self.first_session_delay expected bool", true);
            buffer_write(_buffer, buffer_bool, self.first_session_delay);
        }

        // field: event_deduplication_ids_max_size, type: optional<Int32>
        if (is_undefined(self.event_deduplication_ids_max_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.event_deduplication_ids_max_size)) show_error($"{_where} :: self.event_deduplication_ids_max_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.event_deduplication_ids_max_size);
        }

        // field: launch_deferred_deeplink, type: optional<Bool>
        if (is_undefined(self.launch_deferred_deeplink))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.launch_deferred_deeplink)) show_error($"{_where} :: self.launch_deferred_deeplink expected bool", true);
            buffer_write(_buffer, buffer_bool, self.launch_deferred_deeplink);
        }

        // field: process_deeplinks, type: optional<Bool>
        if (is_undefined(self.process_deeplinks))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.process_deeplinks)) show_error($"{_where} :: self.process_deeplinks expected bool", true);
            buffer_write(_buffer, buffer_bool, self.process_deeplinks);
        }

        // field: store_name, type: optional<String>
        if (is_undefined(self.store_name))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.store_name)) show_error($"{_where} :: self.store_name expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.store_name));
            buffer_write(_buffer, buffer_string, self.store_name);
        }

        // field: store_app_id, type: optional<String>
        if (is_undefined(self.store_app_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.store_app_id)) show_error($"{_where} :: self.store_app_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.store_app_id));
            buffer_write(_buffer, buffer_string, self.store_app_id);
        }

        // field: fb_app_id, type: optional<String>
        if (is_undefined(self.fb_app_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.fb_app_id)) show_error($"{_where} :: self.fb_app_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.fb_app_id));
            buffer_write(_buffer, buffer_string, self.fb_app_id);
        }

        // field: preinstall_tracking, type: optional<Bool>
        if (is_undefined(self.preinstall_tracking))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.preinstall_tracking)) show_error($"{_where} :: self.preinstall_tracking expected bool", true);
            buffer_write(_buffer, buffer_bool, self.preinstall_tracking);
        }

        // field: disable_idfa_reading, type: optional<Bool>
        if (is_undefined(self.disable_idfa_reading))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.disable_idfa_reading)) show_error($"{_where} :: self.disable_idfa_reading expected bool", true);
            buffer_write(_buffer, buffer_bool, self.disable_idfa_reading);
        }

        // field: disable_ad_services, type: optional<Bool>
        if (is_undefined(self.disable_ad_services))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.disable_ad_services)) show_error($"{_where} :: self.disable_ad_services expected bool", true);
            buffer_write(_buffer, buffer_bool, self.disable_ad_services);
        }

        // field: disable_skan_attribution, type: optional<Bool>
        if (is_undefined(self.disable_skan_attribution))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.disable_skan_attribution)) show_error($"{_where} :: self.disable_skan_attribution expected bool", true);
            buffer_write(_buffer, buffer_bool, self.disable_skan_attribution);
        }

        // field: link_me, type: optional<Bool>
        if (is_undefined(self.link_me))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.link_me)) show_error($"{_where} :: self.link_me expected bool", true);
            buffer_write(_buffer, buffer_bool, self.link_me);
        }

        // field: att_consent_waiting_interval, type: optional<Int32>
        if (is_undefined(self.att_consent_waiting_interval))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.att_consent_waiting_interval)) show_error($"{_where} :: self.att_consent_waiting_interval expected number", true);
            buffer_write(_buffer, buffer_s32, self.att_consent_waiting_interval);
        }

        // field: disable_att_usage, type: optional<Bool>
        if (is_undefined(self.disable_att_usage))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.disable_att_usage)) show_error($"{_where} :: self.disable_att_usage expected bool", true);
            buffer_write(_buffer, buffer_bool, self.disable_att_usage);
        }

    }
}

/**
 * @func __AdjustConfig_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AdjustConfig}
 * @ignore
 */
function __AdjustConfig_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AdjustConfig();
    with (_inst)
    {
        // field: app_token, type: String
        buffer_read(_buffer, buffer_u32);
        self.app_token = buffer_read(_buffer, buffer_string);

        // field: environment, type: Int32
        self.environment = buffer_read(_buffer, buffer_s32);

        // field: log_level, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.log_level = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.log_level = undefined;
        }

        // field: url_strategy, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.url_strategy = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.url_strategy = undefined;
        }

        // field: default_tracker, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.default_tracker = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.default_tracker = undefined;
        }

        // field: external_device_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.external_device_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.external_device_id = undefined;
        }

        // field: send_in_background, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.send_in_background = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.send_in_background = undefined;
        }

        // field: cost_data_in_attribution, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.cost_data_in_attribution = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.cost_data_in_attribution = undefined;
        }

        // field: coppa_compliance, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.coppa_compliance = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.coppa_compliance = undefined;
        }

        // field: play_store_kids_compliance, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.play_store_kids_compliance = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.play_store_kids_compliance = undefined;
        }

        // field: device_ids_reading_once, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.device_ids_reading_once = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.device_ids_reading_once = undefined;
        }

        // field: first_session_delay, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.first_session_delay = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.first_session_delay = undefined;
        }

        // field: event_deduplication_ids_max_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.event_deduplication_ids_max_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.event_deduplication_ids_max_size = undefined;
        }

        // field: launch_deferred_deeplink, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.launch_deferred_deeplink = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.launch_deferred_deeplink = undefined;
        }

        // field: process_deeplinks, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.process_deeplinks = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.process_deeplinks = undefined;
        }

        // field: store_name, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.store_name = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.store_name = undefined;
        }

        // field: store_app_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.store_app_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.store_app_id = undefined;
        }

        // field: fb_app_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.fb_app_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.fb_app_id = undefined;
        }

        // field: preinstall_tracking, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.preinstall_tracking = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.preinstall_tracking = undefined;
        }

        // field: disable_idfa_reading, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.disable_idfa_reading = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.disable_idfa_reading = undefined;
        }

        // field: disable_ad_services, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.disable_ad_services = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.disable_ad_services = undefined;
        }

        // field: disable_skan_attribution, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.disable_skan_attribution = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.disable_skan_attribution = undefined;
        }

        // field: link_me, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.link_me = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.link_me = undefined;
        }

        // field: att_consent_waiting_interval, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.att_consent_waiting_interval = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.att_consent_waiting_interval = undefined;
        }

        // field: disable_att_usage, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.disable_att_usage = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.disable_att_usage = undefined;
        }

    }

    return _inst;
}

/**
 * @func __AdjustEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AdjustEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AdjustEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: event_token, type: String
        if (!is_string(self.event_token)) show_error($"{_where} :: self.event_token expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.event_token));
        buffer_write(_buffer, buffer_string, self.event_token);

        // field: revenue, type: optional<Float64>
        if (is_undefined(self.revenue))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.revenue)) show_error($"{_where} :: self.revenue expected number", true);
            buffer_write(_buffer, buffer_f64, self.revenue);
        }

        // field: currency, type: optional<String>
        if (is_undefined(self.currency))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.currency)) show_error($"{_where} :: self.currency expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.currency));
            buffer_write(_buffer, buffer_string, self.currency);
        }

        // field: deduplication_id, type: optional<String>
        if (is_undefined(self.deduplication_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.deduplication_id)) show_error($"{_where} :: self.deduplication_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.deduplication_id));
            buffer_write(_buffer, buffer_string, self.deduplication_id);
        }

        // field: callback_id, type: optional<String>
        if (is_undefined(self.callback_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.callback_id)) show_error($"{_where} :: self.callback_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.callback_id));
            buffer_write(_buffer, buffer_string, self.callback_id);
        }

        // field: product_id, type: optional<String>
        if (is_undefined(self.product_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.product_id)) show_error($"{_where} :: self.product_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.product_id));
            buffer_write(_buffer, buffer_string, self.product_id);
        }

        // field: transaction_id, type: optional<String>
        if (is_undefined(self.transaction_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.transaction_id)) show_error($"{_where} :: self.transaction_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.transaction_id));
            buffer_write(_buffer, buffer_string, self.transaction_id);
        }

        // field: purchase_token, type: optional<String>
        if (is_undefined(self.purchase_token))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.purchase_token)) show_error($"{_where} :: self.purchase_token expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.purchase_token));
            buffer_write(_buffer, buffer_string, self.purchase_token);
        }

        // field: callback_params, type: optional<String[]>
        if (is_undefined(self.callback_params))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.callback_params)) show_error($"{_where} :: self.callback_params expected array", true);
            var __length__ = array_length(self.callback_params);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.callback_params[_i])) show_error($"{_where} :: self.callback_params[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.callback_params[_i]));
                buffer_write(_buffer, buffer_string, self.callback_params[_i]);
            }
        }

        // field: partner_params, type: optional<String[]>
        if (is_undefined(self.partner_params))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.partner_params)) show_error($"{_where} :: self.partner_params expected array", true);
            var __length__ = array_length(self.partner_params);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.partner_params[_i])) show_error($"{_where} :: self.partner_params[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.partner_params[_i]));
                buffer_write(_buffer, buffer_string, self.partner_params[_i]);
            }
        }

    }
}

/**
 * @func __AdjustEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AdjustEvent}
 * @ignore
 */
function __AdjustEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AdjustEvent();
    with (_inst)
    {
        // field: event_token, type: String
        buffer_read(_buffer, buffer_u32);
        self.event_token = buffer_read(_buffer, buffer_string);

        // field: revenue, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.revenue = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.revenue = undefined;
        }

        // field: currency, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.currency = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.currency = undefined;
        }

        // field: deduplication_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.deduplication_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.deduplication_id = undefined;
        }

        // field: callback_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.callback_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.callback_id = undefined;
        }

        // field: product_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.product_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.product_id = undefined;
        }

        // field: transaction_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.transaction_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.transaction_id = undefined;
        }

        // field: purchase_token, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.purchase_token = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.purchase_token = undefined;
        }

        // field: callback_params, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.callback_params = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.callback_params[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.callback_params = undefined;
        }

        // field: partner_params, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.partner_params = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.partner_params[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.partner_params = undefined;
        }

    }

    return _inst;
}

/**
 * @func __AdjustAdRevenue_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AdjustAdRevenue} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AdjustAdRevenue_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: source, type: String
        if (!is_string(self.source)) show_error($"{_where} :: self.source expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.source));
        buffer_write(_buffer, buffer_string, self.source);

        // field: revenue, type: optional<Float64>
        if (is_undefined(self.revenue))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.revenue)) show_error($"{_where} :: self.revenue expected number", true);
            buffer_write(_buffer, buffer_f64, self.revenue);
        }

        // field: currency, type: optional<String>
        if (is_undefined(self.currency))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.currency)) show_error($"{_where} :: self.currency expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.currency));
            buffer_write(_buffer, buffer_string, self.currency);
        }

        // field: ad_impressions_count, type: optional<Int32>
        if (is_undefined(self.ad_impressions_count))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.ad_impressions_count)) show_error($"{_where} :: self.ad_impressions_count expected number", true);
            buffer_write(_buffer, buffer_s32, self.ad_impressions_count);
        }

        // field: network, type: optional<String>
        if (is_undefined(self.network))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.network)) show_error($"{_where} :: self.network expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.network));
            buffer_write(_buffer, buffer_string, self.network);
        }

        // field: unit, type: optional<String>
        if (is_undefined(self.unit))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.unit)) show_error($"{_where} :: self.unit expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.unit));
            buffer_write(_buffer, buffer_string, self.unit);
        }

        // field: placement, type: optional<String>
        if (is_undefined(self.placement))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.placement)) show_error($"{_where} :: self.placement expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.placement));
            buffer_write(_buffer, buffer_string, self.placement);
        }

        // field: callback_params, type: optional<String[]>
        if (is_undefined(self.callback_params))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.callback_params)) show_error($"{_where} :: self.callback_params expected array", true);
            var __length__ = array_length(self.callback_params);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.callback_params[_i])) show_error($"{_where} :: self.callback_params[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.callback_params[_i]));
                buffer_write(_buffer, buffer_string, self.callback_params[_i]);
            }
        }

        // field: partner_params, type: optional<String[]>
        if (is_undefined(self.partner_params))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.partner_params)) show_error($"{_where} :: self.partner_params expected array", true);
            var __length__ = array_length(self.partner_params);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.partner_params[_i])) show_error($"{_where} :: self.partner_params[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.partner_params[_i]));
                buffer_write(_buffer, buffer_string, self.partner_params[_i]);
            }
        }

    }
}

/**
 * @func __AdjustAdRevenue_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AdjustAdRevenue}
 * @ignore
 */
function __AdjustAdRevenue_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AdjustAdRevenue();
    with (_inst)
    {
        // field: source, type: String
        buffer_read(_buffer, buffer_u32);
        self.source = buffer_read(_buffer, buffer_string);

        // field: revenue, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.revenue = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.revenue = undefined;
        }

        // field: currency, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.currency = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.currency = undefined;
        }

        // field: ad_impressions_count, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.ad_impressions_count = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.ad_impressions_count = undefined;
        }

        // field: network, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.network = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.network = undefined;
        }

        // field: unit, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.unit = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.unit = undefined;
        }

        // field: placement, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.placement = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.placement = undefined;
        }

        // field: callback_params, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.callback_params = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.callback_params[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.callback_params = undefined;
        }

        // field: partner_params, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.partner_params = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.partner_params[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.partner_params = undefined;
        }

    }

    return _inst;
}

/**
 * @func __AdjustThirdPartySharing_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AdjustThirdPartySharing} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AdjustThirdPartySharing_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: enabled, type: optional<Bool>
        if (is_undefined(self.enabled))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.enabled)) show_error($"{_where} :: self.enabled expected bool", true);
            buffer_write(_buffer, buffer_bool, self.enabled);
        }

        // field: granular_options, type: optional<String[]>
        if (is_undefined(self.granular_options))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.granular_options)) show_error($"{_where} :: self.granular_options expected array", true);
            var __length__ = array_length(self.granular_options);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.granular_options[_i])) show_error($"{_where} :: self.granular_options[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.granular_options[_i]));
                buffer_write(_buffer, buffer_string, self.granular_options[_i]);
            }
        }

        // field: partner_sharing_settings, type: optional<String[]>
        if (is_undefined(self.partner_sharing_settings))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.partner_sharing_settings)) show_error($"{_where} :: self.partner_sharing_settings expected array", true);
            var __length__ = array_length(self.partner_sharing_settings);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.partner_sharing_settings[_i])) show_error($"{_where} :: self.partner_sharing_settings[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.partner_sharing_settings[_i]));
                buffer_write(_buffer, buffer_string, self.partner_sharing_settings[_i]);
            }
        }

    }
}

/**
 * @func __AdjustThirdPartySharing_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AdjustThirdPartySharing}
 * @ignore
 */
function __AdjustThirdPartySharing_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AdjustThirdPartySharing();
    with (_inst)
    {
        // field: enabled, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.enabled = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.enabled = undefined;
        }

        // field: granular_options, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.granular_options = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.granular_options[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.granular_options = undefined;
        }

        // field: partner_sharing_settings, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.partner_sharing_settings = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.partner_sharing_settings[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.partner_sharing_settings = undefined;
        }

    }

    return _inst;
}

/**
 * @func __AdjustPurchase_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AdjustPurchase} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AdjustPurchase_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: product_id, type: String
        if (!is_string(self.product_id)) show_error($"{_where} :: self.product_id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.product_id));
        buffer_write(_buffer, buffer_string, self.product_id);

        // field: transaction_id, type: optional<String>
        if (is_undefined(self.transaction_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.transaction_id)) show_error($"{_where} :: self.transaction_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.transaction_id));
            buffer_write(_buffer, buffer_string, self.transaction_id);
        }

        // field: purchase_token, type: optional<String>
        if (is_undefined(self.purchase_token))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.purchase_token)) show_error($"{_where} :: self.purchase_token expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.purchase_token));
            buffer_write(_buffer, buffer_string, self.purchase_token);
        }

    }
}

/**
 * @func __AdjustPurchase_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AdjustPurchase}
 * @ignore
 */
function __AdjustPurchase_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AdjustPurchase();
    with (_inst)
    {
        // field: product_id, type: String
        buffer_read(_buffer, buffer_u32);
        self.product_id = buffer_read(_buffer, buffer_string);

        // field: transaction_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.transaction_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.transaction_id = undefined;
        }

        // field: purchase_token, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.purchase_token = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.purchase_token = undefined;
        }

    }

    return _inst;
}

/**
 * @func __AdjustSubscription_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.AdjustSubscription} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __AdjustSubscription_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: price, type: Float64
        if (!is_numeric(self.price)) show_error($"{_where} :: self.price expected number", true);
        buffer_write(_buffer, buffer_f64, self.price);

        // field: currency, type: String
        if (!is_string(self.currency)) show_error($"{_where} :: self.currency expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.currency));
        buffer_write(_buffer, buffer_string, self.currency);

        // field: transaction_id, type: String
        if (!is_string(self.transaction_id)) show_error($"{_where} :: self.transaction_id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.transaction_id));
        buffer_write(_buffer, buffer_string, self.transaction_id);

        // field: product_id, type: optional<String>
        if (is_undefined(self.product_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.product_id)) show_error($"{_where} :: self.product_id expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.product_id));
            buffer_write(_buffer, buffer_string, self.product_id);
        }

        // field: signature, type: optional<String>
        if (is_undefined(self.signature))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.signature)) show_error($"{_where} :: self.signature expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.signature));
            buffer_write(_buffer, buffer_string, self.signature);
        }

        // field: purchase_token, type: optional<String>
        if (is_undefined(self.purchase_token))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.purchase_token)) show_error($"{_where} :: self.purchase_token expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.purchase_token));
            buffer_write(_buffer, buffer_string, self.purchase_token);
        }

        // field: purchase_time_ms, type: optional<Float64>
        if (is_undefined(self.purchase_time_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.purchase_time_ms)) show_error($"{_where} :: self.purchase_time_ms expected number", true);
            buffer_write(_buffer, buffer_f64, self.purchase_time_ms);
        }

        // field: sales_region, type: optional<String>
        if (is_undefined(self.sales_region))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.sales_region)) show_error($"{_where} :: self.sales_region expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.sales_region));
            buffer_write(_buffer, buffer_string, self.sales_region);
        }

        // field: callback_params, type: optional<String[]>
        if (is_undefined(self.callback_params))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.callback_params)) show_error($"{_where} :: self.callback_params expected array", true);
            var __length__ = array_length(self.callback_params);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.callback_params[_i])) show_error($"{_where} :: self.callback_params[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.callback_params[_i]));
                buffer_write(_buffer, buffer_string, self.callback_params[_i]);
            }
        }

        // field: partner_params, type: optional<String[]>
        if (is_undefined(self.partner_params))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.partner_params)) show_error($"{_where} :: self.partner_params expected array", true);
            var __length__ = array_length(self.partner_params);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.partner_params[_i])) show_error($"{_where} :: self.partner_params[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.partner_params[_i]));
                buffer_write(_buffer, buffer_string, self.partner_params[_i]);
            }
        }

    }
}

/**
 * @func __AdjustSubscription_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.AdjustSubscription}
 * @ignore
 */
function __AdjustSubscription_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new AdjustSubscription();
    with (_inst)
    {
        // field: price, type: Float64
        self.price = buffer_read(_buffer, buffer_f64);

        // field: currency, type: String
        buffer_read(_buffer, buffer_u32);
        self.currency = buffer_read(_buffer, buffer_string);

        // field: transaction_id, type: String
        buffer_read(_buffer, buffer_u32);
        self.transaction_id = buffer_read(_buffer, buffer_string);

        // field: product_id, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.product_id = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.product_id = undefined;
        }

        // field: signature, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.signature = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.signature = undefined;
        }

        // field: purchase_token, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.purchase_token = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.purchase_token = undefined;
        }

        // field: purchase_time_ms, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.purchase_time_ms = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.purchase_time_ms = undefined;
        }

        // field: sales_region, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.sales_region = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.sales_region = undefined;
        }

        // field: callback_params, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.callback_params = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.callback_params[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.callback_params = undefined;
        }

        // field: partner_params, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.partner_params = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.partner_params[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.partner_params = undefined;
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function adjust_is_supported (no wrapper is required)


// Skipping function adjust_get_version (no wrapper is required)


// Skipping function adjust_get_last_error (no wrapper is required)


/**
 * @param {Struct.AdjustConfig} _config
 * @returns {Enum.AdjustStatus}
 */
function adjust_init(_config)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _config, type: struct AdjustConfig
    if (_config.__uid != 3206467688) show_error($"{_GMFUNCTION_} :: _config expected AdjustConfig", true);
    __AdjustConfig_encode(_config, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_init(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function adjust_is_initialized (no wrapper is required)


// Skipping function adjust_shutdown (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_attribution_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_attribution_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_event_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_event_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_session_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_session_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_deferred_deeplink_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_deferred_deeplink_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_deeplink_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_deeplink_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_skan_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_skan_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_remote_trigger_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_remote_trigger_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_third_party_sharing_listener(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_third_party_sharing_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Enum.AdjustListener} _listener
 * @returns {Enum.AdjustStatus}
 */
function adjust_remove_listener(_listener)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _listener, type: enum AdjustListener

    if (!is_numeric(_listener)) show_error($"{_GMFUNCTION_} :: _listener expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _listener);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_remove_listener(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Struct.AdjustEvent} _event
 * @returns {Enum.AdjustStatus}
 */
function adjust_track_event(_event)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _event, type: struct AdjustEvent
    if (_event.__uid != 3325046698) show_error($"{_GMFUNCTION_} :: _event expected AdjustEvent", true);
    __AdjustEvent_encode(_event, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_track_event(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Struct.AdjustAdRevenue} _ad_revenue
 * @returns {Enum.AdjustStatus}
 */
function adjust_track_ad_revenue(_ad_revenue)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _ad_revenue, type: struct AdjustAdRevenue
    if (_ad_revenue.__uid != 2284451145) show_error($"{_GMFUNCTION_} :: _ad_revenue expected AdjustAdRevenue", true);
    __AdjustAdRevenue_encode(_ad_revenue, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_track_ad_revenue(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Struct.AdjustSubscription} _subscription
 * @returns {Enum.AdjustStatus}
 */
function adjust_track_subscription(_subscription)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _subscription, type: struct AdjustSubscription
    if (_subscription.__uid != 1886869907) show_error($"{_GMFUNCTION_} :: _subscription expected AdjustSubscription", true);
    __AdjustSubscription_encode(_subscription, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_track_subscription(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Struct.AdjustPurchase} _purchase
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_verify_purchase(_purchase, _callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _purchase, type: struct AdjustPurchase
    if (_purchase.__uid != 2875438565) show_error($"{_GMFUNCTION_} :: _purchase expected AdjustPurchase", true);
    __AdjustPurchase_encode(_purchase, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_verify_purchase(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Struct.AdjustEvent} _event
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_verify_and_track_purchase(_event, _callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _event, type: struct AdjustEvent
    if (_event.__uid != 3325046698) show_error($"{_GMFUNCTION_} :: _event expected AdjustEvent", true);
    __AdjustEvent_encode(_event, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_verify_and_track_purchase(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _key
 * @param {String} _value
 * @returns {Enum.AdjustStatus}
 */
function adjust_add_global_callback_parameter(_key, _value)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_add_global_callback_parameter(_key, _value, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _key
 * @returns {Enum.AdjustStatus}
 */
function adjust_remove_global_callback_parameter(_key)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_remove_global_callback_parameter(_key, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_remove_global_callback_parameters()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_remove_global_callback_parameters(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _key
 * @param {String} _value
 * @returns {Enum.AdjustStatus}
 */
function adjust_add_global_partner_parameter(_key, _value)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_add_global_partner_parameter(_key, _value, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _key
 * @returns {Enum.AdjustStatus}
 */
function adjust_remove_global_partner_parameter(_key)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_remove_global_partner_parameter(_key, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_remove_global_partner_parameters()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_remove_global_partner_parameters(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_enable()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_enable(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_disable()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_disable(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_is_enabled(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_is_enabled(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_switch_to_offline_mode()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_switch_to_offline_mode(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_switch_back_to_online_mode()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_switch_back_to_online_mode(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_gdpr_forget_me()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_gdpr_forget_me(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Struct.AdjustThirdPartySharing} _sharing
 * @returns {Enum.AdjustStatus}
 */
function adjust_track_third_party_sharing(_sharing)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _sharing, type: struct AdjustThirdPartySharing
    if (_sharing.__uid != 1328035919) show_error($"{_GMFUNCTION_} :: _sharing expected AdjustThirdPartySharing", true);
    __AdjustThirdPartySharing_encode(_sharing, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_track_third_party_sharing(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Bool} _eea
 * @param {Bool} _ad_personalization
 * @param {Bool} _ad_user_data
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_google_dma_consent(_eea, _ad_personalization, _ad_user_data)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _eea, type: Bool
    if (!is_bool(_eea)) show_error($"{_GMFUNCTION_} :: _eea expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _eea);

    // param: _ad_personalization, type: Bool
    if (!is_bool(_ad_personalization)) show_error($"{_GMFUNCTION_} :: _ad_personalization expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _ad_personalization);

    // param: _ad_user_data, type: Bool
    if (!is_bool(_ad_user_data)) show_error($"{_GMFUNCTION_} :: _ad_user_data expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _ad_user_data);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_google_dma_consent(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Bool} _enabled
 * @returns {Enum.AdjustStatus}
 */
function adjust_track_measurement_consent(_enabled)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_track_measurement_consent(_enabled, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _token
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_push_token(_token)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_push_token(_token, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _referrer
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_referrer(_referrer)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_referrer(_referrer, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustStatus}
 */
function adjust_end_first_session_delay()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_end_first_session_delay(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Bool} _enabled
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_coppa_compliance_in_delay(_enabled)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_coppa_compliance_in_delay(_enabled, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Bool} _enabled
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_play_store_kids_compliance_in_delay(_enabled)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_play_store_kids_compliance_in_delay(_enabled, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _external_device_id
 * @returns {Enum.AdjustStatus}
 */
function adjust_set_external_device_id_in_delay(_external_device_id)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_set_external_device_id_in_delay(_external_device_id, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _url
 * @param {String} _referrer
 * @returns {Enum.AdjustStatus}
 */
function adjust_process_deeplink(_url, _referrer)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_process_deeplink(_url, _referrer, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {String} _url
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_process_and_resolve_deeplink(_url, _callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _url, type: String
    if (!is_string(_url)) show_error($"{_GMFUNCTION_} :: _url expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_url));
    buffer_write(__args_buffer__, buffer_string, _url);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_process_and_resolve_deeplink(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_get_last_deeplink(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_get_last_deeplink(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_get_adid(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_get_adid(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_get_attribution(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_get_attribution(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_get_advertising_id(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_get_advertising_id(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_get_vendor_id(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_get_vendor_id(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_get_sdk_version(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_get_sdk_version(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_request_tracking_authorization(_callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_request_tracking_authorization(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @returns {Enum.AdjustAttStatus}
 */
function adjust_get_tracking_authorization_status()
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_get_tracking_authorization_status(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Real} _conversion_value
 * @param {String} _coarse_value
 * @param {Bool} _lock_window
 * @param {Function} _callback
 * @returns {Enum.AdjustStatus}
 */
function adjust_update_skan_conversion_value(_conversion_value, _coarse_value, _lock_window, _callback)
{
    var __available__ = __GMAdjust_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMAdjust_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _conversion_value, type: Int32
    if (!is_numeric(_conversion_value)) show_error($"{_GMFUNCTION_} :: _conversion_value expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _conversion_value);

    // param: _coarse_value, type: String
    if (!is_string(_coarse_value)) show_error($"{_GMFUNCTION_} :: _coarse_value expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_coarse_value));
    buffer_write(__args_buffer__, buffer_string, _coarse_value);

    // param: _lock_window, type: Bool
    if (!is_bool(_lock_window)) show_error($"{_GMFUNCTION_} :: _lock_window expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _lock_window);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __adjust_update_skan_conversion_value(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/// @ignore
function __GMAdjust_get_decoders()
{
    static __decoders__ = [
        __AdjustConfig_decode,
        __AdjustEvent_decode,
        __AdjustAdRevenue_decode,
        __AdjustThirdPartySharing_decode,
        __AdjustPurchase_decode,
        __AdjustSubscription_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMAdjust_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMAdjust_invocation_handler, __GMAdjust_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMAdjust_is_available()
{
    static __available__ = extension_exists("GMAdjust");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export AdjustStatus, AdjustEnvironment, AdjustLogLevel, AdjustUrlStrategy, AdjustAttStatus, AdjustListener, AdjustConfig, AdjustEvent, AdjustAdRevenue, AdjustThirdPartySharing, AdjustPurchase, AdjustSubscription, adjust_init, adjust_set_attribution_listener, adjust_set_event_listener, adjust_set_session_listener, adjust_set_deferred_deeplink_listener, adjust_set_deeplink_listener, adjust_set_skan_listener, adjust_set_remote_trigger_listener, adjust_set_third_party_sharing_listener, adjust_remove_listener, adjust_track_event, adjust_track_ad_revenue, adjust_track_subscription, adjust_verify_purchase, adjust_verify_and_track_purchase, adjust_add_global_callback_parameter, adjust_remove_global_callback_parameter, adjust_remove_global_callback_parameters, adjust_add_global_partner_parameter, adjust_remove_global_partner_parameter, adjust_remove_global_partner_parameters, adjust_enable, adjust_disable, adjust_is_enabled, adjust_switch_to_offline_mode, adjust_switch_back_to_online_mode, adjust_gdpr_forget_me, adjust_track_third_party_sharing, adjust_set_google_dma_consent, adjust_track_measurement_consent, adjust_set_push_token, adjust_set_referrer, adjust_end_first_session_delay, adjust_set_coppa_compliance_in_delay, adjust_set_play_store_kids_compliance_in_delay, adjust_set_external_device_id_in_delay, adjust_process_deeplink, adjust_process_and_resolve_deeplink, adjust_get_last_deeplink, adjust_get_adid, adjust_get_attribution, adjust_get_advertising_id, adjust_get_vendor_id, adjust_get_sdk_version, adjust_request_tracking_authorization, adjust_get_tracking_authorization_status, adjust_update_skan_conversion_value
