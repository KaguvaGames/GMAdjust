// GMAdjust for HTML5: Adjust's Web SDK (https://github.com/adjust/web_sdk), loaded from Adjust's CDN at adjust_init.
//
// GMAdjust's GML wrappers (scripts/GMAdjust_API, made by extgen) are the same on every platform: they write each call's
// arguments into an ExtensionCore buffer and pass its address. In the browser runner buffer_get_address gives the
// buffer's ArrayBuffer, so this file reads the same wire format the native code reads (little endian; string = u32
// length + bytes + NUL; bool = 1 byte; optional = presence byte; struct = fields in order; callback = u64 handle).
// Status codes go into the return buffer as an s32, like the native code. Callbacks are queued here and handed to
// ExtensionCore through __EXT_NATIVE__GMAdjust_invocation_handler, which GML polls every frame.
//
// What the Web SDK has: init, events (revenue, dedup id, callback / partner params), attribution (listener and
// getter, with the adid), global params, offline mode, stop / restart (disable / enable), GDPR forget me and
// third-party sharing (including Google DMA). Everything else answers AdjustStatus.NotSupported, and every one-shot
// callback is still called exactly once.

(function () {
    "use strict";

    var VERSION = "GMAdjust 1.0.0 (HTML5)";
    // Pinned on purpose: a new Web SDK is a deliberate upgrade. window.GMADJUST_WEB_SDK_URL overrides it, and a page
    // that already loaded the SDK itself (window.Adjust.initSdk) is used as it is.
    var SDK_URL = "https://cdn.adjust.com/adjust-5.8.4.min.js";
    var SDK_VERSION = "web5.8.4";
    var TIMEOUT_MS = 10000;

    // AdjustStatus
    var OK = 0, NOT_INITIALIZED = -1, NOT_SUPPORTED = -2, INVALID_ARGUMENT = -3, ALREADY_INITIALIZED = -4,
        BUSY = -6, SDK_ERROR = -100;
    // AdjustListener
    var L_ATTRIBUTION = 0, L_EVENT = 1, L_SESSION = 2, L_DEFERRED = 3, L_DEEPLINK = 4, L_SKAN = 5, L_REMOTE = 6,
        L_SHARING = 7, L_COUNT = 8;
    var MAX_PENDING = 32;
    // ExtensionCore wire tags (GM buffer types for values)
    var T_STRUCT = 255, T_ARRAY = 254, T_UNDEFINED = 251, T_BOOL = 10, T_STRING = 11, T_F64 = 9, T_S32 = 6;

    var enc = (typeof TextEncoder !== "undefined") ? new TextEncoder() : null;
    var dec = (typeof TextDecoder !== "undefined") ? new TextDecoder() : null;

    var st = {
        lastError: "",
        queue: [],                 // packets for the invocation handler
        listeners: [],             // handle per AdjustListener (or null)
        pending: [],               // payloads waiting for a listener
        initialized: false,        // adjust_init accepted
        started: false,            // Adjust.initSdk ran
        loadFailed: "",
        preInit: [],               // SDK calls made before the SDK started
        enabled: true,
        offline: false,
        sharing: true,             // the last third-party sharing state sent (Adjust's default: on)
        attribution: null
    };
    for (var i = 0; i < L_COUNT; i++) { st.listeners.push(null); st.pending.push([]); }

    function fail(code, fn, what) {
        st.lastError = fn + ": " + what;
        console.warn("GMAdjust: " + st.lastError);
        return code;
    }
    function ok() { st.lastError = ""; return OK; }

    // -----------------------------------------------------------------------------------------------------------------
    // Reading arguments
    // -----------------------------------------------------------------------------------------------------------------

    function toArrayBuffer(p) {
        if (p instanceof ArrayBuffer) return p;
        if (p && p.buffer instanceof ArrayBuffer) return p.buffer;
        return null;
    }

    function Reader(p) {
        var ab = toArrayBuffer(p);
        this.ok = ab !== null;
        this.v = this.ok ? new DataView(ab) : null;
        this.b = this.ok ? new Uint8Array(ab) : null;
        this.p = 0;
    }
    Reader.prototype.u8 = function () { return this.v.getUint8(this.p++); };
    Reader.prototype.bool = function () { return this.u8() !== 0; };
    Reader.prototype.s32 = function () { var x = this.v.getInt32(this.p, true); this.p += 4; return x; };
    Reader.prototype.u32 = function () { var x = this.v.getUint32(this.p, true); this.p += 4; return x; };
    Reader.prototype.f64 = function () { var x = this.v.getFloat64(this.p, true); this.p += 8; return x; };
    Reader.prototype.u64 = function () {          // kept as two halves: written back unchanged
        var lo = this.v.getUint32(this.p, true), hi = this.v.getUint32(this.p + 4, true);
        this.p += 8;
        return { lo: lo, hi: hi };
    };
    Reader.prototype.str = function () {
        var n = this.u32(), s;
        if (dec) s = dec.decode(this.b.subarray(this.p, this.p + n));
        else { s = ""; for (var k = 0; k < n; k++) s += String.fromCharCode(this.b[this.p + k]); }
        this.p += n + 1;                         // + the NUL buffer_string writes
        return s;
    };
    Reader.prototype.opt = function (read) { return this.bool() ? read.call(this) : undefined; };
    Reader.prototype.strs = function () {
        if (!this.bool()) return undefined;
        var n = this.u32(), out = [];
        for (var k = 0; k < n; k++) out.push(this.str());
        return out;
    };

    // Writes an s32 status into the GML return buffer
    function ret(p, status) {
        var ab = toArrayBuffer(p);
        if (ab && ab.byteLength >= 4) new DataView(ab).setInt32(0, status, true);
        return 0;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Callback packets (the same bytes as gm::wire on Android / iOS)
    // -----------------------------------------------------------------------------------------------------------------

    function Sink() { this.bytes = []; }
    Sink.prototype.u8 = function (x) { this.bytes.push(x & 255); };
    Sink.prototype.u16 = function (x) { this.bytes.push(x & 255, (x >>> 8) & 255); };
    Sink.prototype.u32 = function (x) { this.bytes.push(x & 255, (x >>> 8) & 255, (x >>> 16) & 255, (x >>> 24) & 255); };
    Sink.prototype.f64 = function (x) {
        var b = new Uint8Array(new Float64Array([+x || 0]).buffer);
        for (var k = 0; k < 8; k++) this.bytes.push(b[k]);
    };
    Sink.prototype.u64 = function (h) { this.u32(h.lo); this.u32(h.hi); };
    Sink.prototype.rawStr = function (s) {
        s = (s === undefined || s === null) ? "" : String(s);
        var e;
        if (enc) e = enc.encode(s);
        else { e = []; for (var k = 0; k < s.length; k++) e.push(s.charCodeAt(k) & 127); }
        this.u32(e.length);
        for (var j = 0; j < e.length; j++) this.bytes.push(e[j]);
        this.bytes.push(0);
    };
    // A tagged value: string, number (f64, or s32 when wrapped with S32()), bool, undefined, plain object, array
    function S32(v) { return { __s32: v | 0 }; }
    Sink.prototype.value = function (v) {
        if (v === undefined || v === null) { this.u8(T_UNDEFINED); return; }
        if (typeof v === "boolean") { this.u8(T_BOOL); this.u8(v ? 1 : 0); return; }
        if (typeof v === "string") { this.u8(T_STRING); this.rawStr(v); return; }
        if (typeof v === "number") { this.u8(T_F64); this.f64(v); return; }
        if (typeof v === "object" && "__s32" in v) {
            this.u8(T_S32);
            var b = [v.__s32 & 255, (v.__s32 >>> 8) & 255, (v.__s32 >>> 16) & 255, (v.__s32 >>> 24) & 255];
            for (var k = 0; k < 4; k++) this.bytes.push(b[k]);
            return;
        }
        if (Array.isArray(v)) {
            this.u8(T_ARRAY); this.u16(v.length);
            for (var a = 0; a < v.length; a++) this.value(v[a]);
            return;
        }
        var keys = Object.keys(v);
        this.u8(T_STRUCT); this.u16(keys.length);
        for (var n = 0; n < keys.length; n++) { this.value(keys[n]); this.value(v[keys[n]]); }
    };

    function callHandle(h, payload) {
        var s = new Sink();
        s.u64(h); s.u8(1);                        // command 1: execute
        s.u8(T_ARRAY); s.u16(1);                  // one argument: the result struct
        s.value(payload);
        st.queue.push(s.bytes);
    }
    function releaseHandle(h) {
        var s = new Sink();
        s.u64(h); s.u8(2);                        // command 2: release
        st.queue.push(s.bytes);
    }
    function result(status, message, extra) {
        var r = { success: status === OK, status: S32(status), error_message: message || "" };
        if (extra) for (var k in extra) if (Object.prototype.hasOwnProperty.call(extra, k)) r[k] = extra[k];
        return r;
    }
    // A one-shot callback: called once, then released
    function answer(h, status, message, extra) {
        callHandle(h, result(status, message, extra));
        releaseHandle(h);
    }
    // Fails a one-shot call: records the error, answers the callback, returns the status
    function failCb(h, status, fn, what, extra) {
        fail(status, fn, what);
        answer(h, status, st.lastError, extra);
        return status;
    }

    function deliver(kind, payload, keepLatestOnly) {
        var h = st.listeners[kind];
        if (h) { callHandle(h, payload); return; }
        var q = st.pending[kind];
        if (keepLatestOnly) q.length = 0;
        q.push(payload);
        while (q.length > MAX_PENDING) q.shift();
    }

    function setListener(kind, h) {
        if (st.listeners[kind]) releaseHandle(st.listeners[kind]);
        st.listeners[kind] = h;
        var q = st.pending[kind].splice(0);
        for (var k = 0; k < q.length; k++) callHandle(h, q[k]);
        return ok();
    }

    // -----------------------------------------------------------------------------------------------------------------
    // The Web SDK
    // -----------------------------------------------------------------------------------------------------------------

    function sdk() {
        return (typeof window !== "undefined" && window.Adjust && typeof window.Adjust.initSdk === "function")
            ? window.Adjust : null;
    }

    function params(flat) {
        var out = [];
        if (!flat) return out;
        for (var k = 0; k + 1 < flat.length; k += 2) out.push({ key: flat[k], value: flat[k + 1] });
        return out;
    }

    // Runs fn(Adjust) now when the SDK is started, else when it starts
    function whenStarted(fn) {
        if (st.started || st.loadFailed) {    // after a failed load fn gets null, so callbacks still run once
            try { fn(st.started ? sdk() : null); } catch (e) { console.warn("GMAdjust: " + e); }
        } else {
            st.preInit.push(fn);
        }
    }

    function attributionStruct(a) {
        if (!a) return undefined;
        return {
            tracker_token: a.tracker_token || "", tracker_name: a.tracker_name || "", network: a.network || "",
            campaign: a.campaign || "", adgroup: a.adgroup || "", creative: a.creative || "",
            click_label: a.click_label || "", cost_type: "", cost_amount: undefined, cost_currency: "",
            fb_install_referrer: "", json: JSON.stringify(a), adid: a.adid || "", state: a.state || ""
        };
    }

    function withTimeout(promise) {
        return new Promise(function (resolve, reject) {
            var t = setTimeout(function () { reject(new Error("timed out after " + (TIMEOUT_MS / 1000) + " s")); }, TIMEOUT_MS);
            promise.then(function (v) { clearTimeout(t); resolve(v); }, function (e) { clearTimeout(t); reject(e); });
        });
    }

    // The SDK can't start: every call made so far (and later) runs with null, so its callback still runs once
    function sdkFailed(why) {
        st.loadFailed = why;
        fail(SDK_ERROR, "adjust_init", why);
        var calls = st.preInit.splice(0);
        for (var k = 0; k < calls.length; k++) {
            try { calls[k](null); } catch (e) { console.warn("GMAdjust: " + e); }
        }
    }

    function startSdk(options) {
        var A = sdk();
        if (!A) { sdkFailed("the Adjust Web SDK did not load"); return; }
        try {
            A.initSdk(options);
        } catch (e) {
            sdkFailed("Adjust.initSdk threw: " + e);
            return;
        }
        st.started = true;
        if (st.offline) A.switchToOfflineMode();
        if (!st.enabled) A.stop();
        var calls = st.preInit.splice(0);
        for (var k = 0; k < calls.length; k++) {
            try { calls[k](A); } catch (e2) { console.warn("GMAdjust: " + e2); }
        }
    }

    function loadSdk(options) {
        if (sdk()) { startSdk(options); return; }
        var url = (typeof window !== "undefined" && window.GMADJUST_WEB_SDK_URL) || SDK_URL;
        var tag = document.createElement("script");
        tag.async = true;
        tag.src = url;
        tag.onload = function () { startSdk(options); };
        tag.onerror = function () {
            sdkFailed("could not load " + url + " (offline, or blocked by an ad blocker / content policy)");
        };
        (document.head || document.documentElement).appendChild(tag);
    }

    var LOG_LEVELS = ["verbose", "verbose", "info", "warning", "error", "error", "none"];

    // -----------------------------------------------------------------------------------------------------------------
    // Entry points (externalName = __EXT_NATIVE__<function>)
    // -----------------------------------------------------------------------------------------------------------------

    var api = {};

    api.__EXT_NATIVE__adjust_is_supported = function () { return 1; };
    api.__EXT_NATIVE__adjust_get_version = function () { return VERSION; };
    api.__EXT_NATIVE__adjust_get_last_error = function () { return st.lastError; };
    api.__EXT_NATIVE__adjust_is_initialized = function () { return st.initialized ? 1 : 0; };

    api.__EXT_NATIVE__adjust_shutdown = function () {
        // The Web SDK keeps running; only drop what calls back into GML
        for (var k = 0; k < L_COUNT; k++) {
            if (st.listeners[k]) releaseHandle(st.listeners[k]);
            st.listeners[k] = null;
            st.pending[k].length = 0;
        }
        return 0;
    };

    api.__EXT_NATIVE__adjust_init = function (args, len, rp, rs) {
        var fn = "adjust_init";
        var r = new Reader(args); if (!r.ok) return ret(rp, fail(SDK_ERROR, fn, "no argument buffer"));
        var c = {};
        c.app_token = r.str();
        c.environment = r.s32();
        c.log_level = r.opt(r.s32);
        c.url_strategy = r.opt(r.s32);
        c.default_tracker = r.opt(r.str);
        c.external_device_id = r.opt(r.str);
        r.opt(r.bool); r.opt(r.bool); r.opt(r.bool); r.opt(r.bool); r.opt(r.bool); r.opt(r.bool);  // send_in_background .. first_session_delay
        c.event_deduplication_ids_max_size = r.opt(r.s32);
        // the rest (deep link flags, store info, iOS / Android only switches) have no Web SDK equivalent

        if (st.initialized) return ret(rp, fail(ALREADY_INITIALIZED, fn, "already initialized"));
        if (!c.app_token) return ret(rp, fail(INVALID_ARGUMENT, fn, "app_token is empty"));
        if (c.app_token.length !== 12)
            return ret(rp, fail(INVALID_ARGUMENT, fn, "app_token must be the 12-character token from the Adjust dashboard"));
        if (c.environment !== 0 && c.environment !== 1)
            return ret(rp, fail(INVALID_ARGUMENT, fn, "environment must be AdjustEnvironment.Sandbox or .Production"));
        if (c.log_level !== undefined && (c.log_level < 0 || c.log_level > 6))
            return ret(rp, fail(INVALID_ARGUMENT, fn, "log_level must be an AdjustLogLevel"));
        if (c.url_strategy !== undefined && (c.url_strategy < 0 || c.url_strategy > 6))
            return ret(rp, fail(INVALID_ARGUMENT, fn, "url_strategy must be an AdjustUrlStrategy"));
        if (typeof document === "undefined") return ret(rp, fail(NOT_SUPPORTED, fn, "no document to load the Web SDK into"));

        var options = {
            appToken: c.app_token,
            environment: c.environment === 1 ? "production" : "sandbox",
            logLevel: (c.log_level !== undefined && c.log_level >= 0 && c.log_level <= 6) ? LOG_LEVELS[c.log_level]
                : (c.environment === 1 ? "error" : "info"),
            attributionCallback: function (e, a) {
                st.attribution = a;
                if (a) deliver(L_ATTRIBUTION, attributionStruct(a), true);
            }
        };
        if (c.default_tracker) options.defaultTracker = c.default_tracker;
        if (c.external_device_id) options.externalDeviceId = c.external_device_id;
        if (c.event_deduplication_ids_max_size !== undefined && c.event_deduplication_ids_max_size > 0)
            options.eventDeduplicationListLimit = c.event_deduplication_ids_max_size;
        switch (c.url_strategy) {
            case 1: options.urlStrategy = "india"; break;
            case 2: options.urlStrategy = "china"; break;
            case 3: options.urlStrategy = { domains: ["adjust.cn"], useSubdomains: true, isDataResidency: false }; break;
            case 4: options.dataResidency = "EU"; break;
            case 5: options.dataResidency = "TR"; break;
            case 6: options.dataResidency = "US"; break;
            default: break;
        }

        st.initialized = true;
        loadSdk(options);
        return ret(rp, ok());
    };

    function listenerEntry(kind, supported, name) {
        return function (args, len, rp, rs) {
            var r = new Reader(args); if (!r.ok) return ret(rp, fail(SDK_ERROR, name, "no argument buffer"));
            var h = r.u64();
            if (!supported) {
                releaseHandle(h);
                return ret(rp, fail(NOT_SUPPORTED, name, "the Adjust Web SDK has no such callback"));
            }
            return ret(rp, setListener(kind, h));
        };
    }
    api.__EXT_NATIVE__adjust_set_attribution_listener = listenerEntry(L_ATTRIBUTION, true, "adjust_set_attribution_listener");
    api.__EXT_NATIVE__adjust_set_event_listener = listenerEntry(L_EVENT, true, "adjust_set_event_listener");
    api.__EXT_NATIVE__adjust_set_session_listener = listenerEntry(L_SESSION, false, "adjust_set_session_listener");
    api.__EXT_NATIVE__adjust_set_deferred_deeplink_listener = listenerEntry(L_DEFERRED, false, "adjust_set_deferred_deeplink_listener");
    api.__EXT_NATIVE__adjust_set_deeplink_listener = listenerEntry(L_DEEPLINK, false, "adjust_set_deeplink_listener");
    api.__EXT_NATIVE__adjust_set_skan_listener = listenerEntry(L_SKAN, false, "adjust_set_skan_listener");
    api.__EXT_NATIVE__adjust_set_remote_trigger_listener = listenerEntry(L_REMOTE, false, "adjust_set_remote_trigger_listener");
    api.__EXT_NATIVE__adjust_set_third_party_sharing_listener = listenerEntry(L_SHARING, false, "adjust_set_third_party_sharing_listener");

    api.__EXT_NATIVE__adjust_remove_listener = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var kind = r.s32();
        if (kind < 0 || kind >= L_COUNT || (kind | 0) !== kind)
            return ret(rp, fail(INVALID_ARGUMENT, "adjust_remove_listener", "unknown AdjustListener " + kind));
        if (st.listeners[kind]) releaseHandle(st.listeners[kind]);
        st.listeners[kind] = null;
        st.pending[kind].length = 0;
        return ret(rp, ok());
    };

    function readEvent(r) {
        return {
            event_token: r.str(), revenue: r.opt(r.f64), currency: r.opt(r.str), deduplication_id: r.opt(r.str),
            callback_id: r.opt(r.str), product_id: r.opt(r.str), transaction_id: r.opt(r.str),
            purchase_token: r.opt(r.str), callback_params: r.strs(), partner_params: r.strs()
        };
    }
    function checkEvent(fn, e) {
        if (!e.event_token) return fail(INVALID_ARGUMENT, fn, "event_token is empty");
        if (e.revenue !== undefined && !e.currency) return fail(INVALID_ARGUMENT, fn, "revenue needs a currency");
        if ((e.callback_params && e.callback_params.length % 2) || (e.partner_params && e.partner_params.length % 2))
            return fail(INVALID_ARGUMENT, fn, "callback_params / partner_params must be key, value pairs");
        return OK;
    }

    api.__EXT_NATIVE__adjust_track_event = function (args, len, rp, rs) {
        var fn = "adjust_track_event";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var e = readEvent(r);
        if (!st.initialized) return ret(rp, fail(NOT_INITIALIZED, fn, "call adjust_init first"));
        var status = checkEvent(fn, e);
        if (status !== OK) return ret(rp, status);
        var p = { eventToken: e.event_token };
        if (e.revenue !== undefined) { p.revenue = e.revenue; p.currency = e.currency; }
        if (e.deduplication_id) p.deduplicationId = e.deduplication_id;
        if (e.callback_params) p.callbackParams = params(e.callback_params);
        if (e.partner_params) p.partnerParams = params(e.partner_params);
        var report = function (success, message) {
            deliver(L_EVENT, {
                success: success, event_token: e.event_token, callback_id: e.callback_id || "", message: message,
                timestamp: new Date().toISOString(), adid: (st.attribution && st.attribution.adid) || "",
                will_retry: false, json: ""
            }, false);
        };
        whenStarted(function (A) {
            if (!A) { report(false, st.loadFailed); return; }
            var pr;
            try { pr = A.trackEvent(p); } catch (err) { report(false, String(err)); return; }
            if (pr && typeof pr.then === "function")
                pr.then(function () { report(true, "Event tracked"); },
                        function (err) { report(false, String((err && err.message) || err || "trackEvent failed")); });
        });
        return ret(rp, ok());
    };

    api.__EXT_NATIVE__adjust_track_ad_revenue = function (args, len, rp, rs) {
        var fn = "adjust_track_ad_revenue";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var source = r.str(), revenue = r.opt(r.f64), currency = r.opt(r.str);
        r.opt(r.s32); r.opt(r.str); r.opt(r.str); r.opt(r.str);
        var cp = r.strs(), pp = r.strs();
        if (!source) return ret(rp, fail(INVALID_ARGUMENT, fn, "source is empty"));
        if (revenue !== undefined && !currency) return ret(rp, fail(INVALID_ARGUMENT, fn, "revenue needs a currency"));
        if ((cp && cp.length % 2) || (pp && pp.length % 2)) return ret(rp, fail(INVALID_ARGUMENT, fn, "params must be [key, value, ...] pairs"));
        return ret(rp, fail(NOT_SUPPORTED, fn, "not available in the Adjust Web SDK"));
    };
    api.__EXT_NATIVE__adjust_track_subscription = function (args, len, rp, rs) {
        var fn = "adjust_track_subscription";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        r.f64(); var currency = r.str(), tx = r.str();
        r.opt(r.str); r.opt(r.str); r.opt(r.str); r.opt(r.f64); r.opt(r.str);
        var cp = r.strs(), pp = r.strs();
        if (!currency || !tx) return ret(rp, fail(INVALID_ARGUMENT, fn, "currency and transaction_id are required"));
        if ((cp && cp.length % 2) || (pp && pp.length % 2)) return ret(rp, fail(INVALID_ARGUMENT, fn, "params must be [key, value, ...] pairs"));
        return ret(rp, fail(NOT_SUPPORTED, fn, "not available in the Adjust Web SDK"));
    };

    function verifyFields() { return { verification_status: "not_verified", code: S32(0), message: "" }; }
    api.__EXT_NATIVE__adjust_verify_purchase = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var product = r.str(); r.opt(r.str); r.opt(r.str);
        var h = r.u64();
        if (!product) return ret(rp, failCb(h, INVALID_ARGUMENT, "adjust_verify_purchase", "product_id is empty", verifyFields()));
        return ret(rp, failCb(h, NOT_SUPPORTED, "adjust_verify_purchase", "not available in the Adjust Web SDK", verifyFields()));
    };
    api.__EXT_NATIVE__adjust_verify_and_track_purchase = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var ev = readEvent(r);
        var h = r.u64();
        if (!ev.event_token) return ret(rp, failCb(h, INVALID_ARGUMENT, "adjust_verify_and_track_purchase", "event_token is empty", verifyFields()));
        return ret(rp, failCb(h, NOT_SUPPORTED, "adjust_verify_and_track_purchase", "not available in the Adjust Web SDK", verifyFields()));
    };

    // Global parameters: (key, value, ret_ptr, ret_size) / (key, ret_ptr, ret_size) / (ret_ptr, ret_size)
    api.__EXT_NATIVE__adjust_add_global_callback_parameter = function (key, value, rp) {
        if (!key) return ret(rp, fail(INVALID_ARGUMENT, "adjust_add_global_callback_parameter", "key is empty"));
        whenStarted(function (A) { if (A) A.addGlobalCallbackParameters([{ key: String(key), value: String(value) }]); });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_add_global_partner_parameter = function (key, value, rp) {
        if (!key) return ret(rp, fail(INVALID_ARGUMENT, "adjust_add_global_partner_parameter", "key is empty"));
        whenStarted(function (A) { if (A) A.addGlobalPartnerParameters([{ key: String(key), value: String(value) }]); });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_remove_global_callback_parameter = function (key, rp) {
        if (!key) return ret(rp, fail(INVALID_ARGUMENT, "adjust_remove_global_callback_parameter", "key is empty"));
        whenStarted(function (A) { if (A) A.removeGlobalCallbackParameter(String(key)); });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_remove_global_partner_parameter = function (key, rp) {
        if (!key) return ret(rp, fail(INVALID_ARGUMENT, "adjust_remove_global_partner_parameter", "key is empty"));
        whenStarted(function (A) { if (A) A.removeGlobalPartnerParameter(String(key)); });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_remove_global_callback_parameters = function (rp) {
        whenStarted(function (A) { if (A) A.clearGlobalCallbackParameters(); });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_remove_global_partner_parameters = function (rp) {
        whenStarted(function (A) { if (A) A.clearGlobalPartnerParameters(); });
        return ret(rp, ok());
    };

    api.__EXT_NATIVE__adjust_enable = function (rp) {
        st.enabled = true;
        if (st.started) sdk().restart();
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_disable = function (rp) {
        st.enabled = false;
        if (st.started) sdk().stop();
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_is_enabled = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var h = r.u64();
        if (!st.initialized)
            return ret(rp, failCb(h, NOT_INITIALIZED, "adjust_is_enabled", "call adjust_init first", { enabled: false }));
        answer(h, OK, "", { enabled: st.enabled });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_switch_to_offline_mode = function (rp) {
        st.offline = true;
        if (st.started) sdk().switchToOfflineMode();
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_switch_back_to_online_mode = function (rp) {
        st.offline = false;
        if (st.started) sdk().switchBackToOnlineMode();
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_gdpr_forget_me = function (rp) {
        st.enabled = false;
        whenStarted(function (A) { if (A) A.gdprForgetMe(); });
        return ret(rp, ok());
    };

    function sharingCall(enabled, granular, partner) {
        whenStarted(function (A) {
            if (!A || typeof A.ThirdPartySharing !== "function") return;
            // The Web SDK has no "leave sharing as it is": every call sends enable or disable. Send the last state.
            if (enabled !== undefined) st.sharing = enabled;
            var t = new A.ThirdPartySharing(st.sharing);
            var k;
            for (k = 0; granular && k + 2 < granular.length; k += 3)
                t.addGranularOption(granular[k], granular[k + 1], granular[k + 2]);
            for (k = 0; partner && k + 2 < partner.length; k += 3)
                t.addPartnerSharingSetting(partner[k], partner[k + 1], partner[k + 2] === "true" || partner[k + 2] === "1");
            A.trackThirdPartySharing(t);
        });
    }

    api.__EXT_NATIVE__adjust_track_third_party_sharing = function (args, len, rp, rs) {
        var fn = "adjust_track_third_party_sharing";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var enabled = r.opt(r.bool), granular = r.strs(), partner = r.strs();
        if ((granular && granular.length % 3) || (partner && partner.length % 3))
            return ret(rp, fail(INVALID_ARGUMENT, fn, "granular_options / partner_sharing_settings must be groups of 3"));
        if (enabled === false && !granular && !partner) {
            st.sharing = false;
            whenStarted(function (A) { if (A) A.disableThirdPartySharing(); });
            return ret(rp, ok());
        }
        sharingCall(enabled, granular, partner);
        return ret(rp, ok());
    };

    api.__EXT_NATIVE__adjust_set_google_dma_consent = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var eea = r.bool(), pers = r.bool(), data = r.bool();
        sharingCall(undefined, ["google_dma", "eea", eea ? "1" : "0",
                                "google_dma", "ad_personalization", pers ? "1" : "0",
                                "google_dma", "ad_user_data", data ? "1" : "0"], undefined);
        return ret(rp, ok());
    };

    api.__EXT_NATIVE__adjust_track_measurement_consent = function (enabled, rp) {
        return ret(rp, fail(NOT_SUPPORTED, "adjust_track_measurement_consent", "not available in the Adjust Web SDK"));
    };
    api.__EXT_NATIVE__adjust_set_push_token = function (token, rp) {
        if (!token) return ret(rp, fail(INVALID_ARGUMENT, "adjust_set_push_token", "token is empty"));
        return ret(rp, fail(NOT_SUPPORTED, "adjust_set_push_token", "not available in the Adjust Web SDK"));
    };
    api.__EXT_NATIVE__adjust_set_referrer = function (referrer, rp) {
        if (!referrer) return ret(rp, fail(INVALID_ARGUMENT, "adjust_set_referrer", "referrer is empty"));
        whenStarted(function (A) { if (A) A.setReferrer(String(referrer)); });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_end_first_session_delay = function (rp) {
        return ret(rp, fail(NOT_SUPPORTED, "adjust_end_first_session_delay", "not available in the Adjust Web SDK"));
    };
    api.__EXT_NATIVE__adjust_set_coppa_compliance_in_delay = function (enabled, rp) {
        return ret(rp, fail(NOT_SUPPORTED, "adjust_set_coppa_compliance_in_delay", "not available in the Adjust Web SDK"));
    };
    api.__EXT_NATIVE__adjust_set_play_store_kids_compliance_in_delay = function (enabled, rp) {
        return ret(rp, fail(NOT_SUPPORTED, "adjust_set_play_store_kids_compliance_in_delay", "not available in the Adjust Web SDK"));
    };
    api.__EXT_NATIVE__adjust_set_external_device_id_in_delay = function (id, rp) {
        return ret(rp, fail(NOT_SUPPORTED, "adjust_set_external_device_id_in_delay", "not available in the Adjust Web SDK"));
    };

    api.__EXT_NATIVE__adjust_process_deeplink = function (url, referrer, rp) {
        if (!url) return ret(rp, fail(INVALID_ARGUMENT, "adjust_process_deeplink", "url is empty"));
        return ret(rp, fail(NOT_SUPPORTED, "adjust_process_deeplink", "the Web SDK reads the page URL itself"));
    };
    api.__EXT_NATIVE__adjust_process_and_resolve_deeplink = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var url = r.str(), h = r.u64();
        if (!url) return ret(rp, failCb(h, INVALID_ARGUMENT, "adjust_process_and_resolve_deeplink", "url is empty", { url: "" }));
        return ret(rp, failCb(h, NOT_SUPPORTED, "adjust_process_and_resolve_deeplink",
                              "the Web SDK reads the page URL itself", { url: "" }));
    };
    api.__EXT_NATIVE__adjust_get_last_deeplink = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        return ret(rp, failCb(r.u64(), NOT_SUPPORTED, "adjust_get_last_deeplink", "not available in the Adjust Web SDK", { url: "" }));
    };

    // Waits for the attribution (it carries the adid), at most TIMEOUT_MS
    function attributionThen(fn, h, onDone, empty) {
        if (!st.initialized) return failCb(h, NOT_INITIALIZED, fn, "call adjust_init first", empty);
        whenStarted(function (A) {
            if (!A) { failCb(h, SDK_ERROR, fn, st.loadFailed, empty); return; }
            withTimeout(A.waitForAttribution()).then(function (a) {
                st.attribution = a;
                st.lastError = "";
                answer(h, OK, "", onDone(a));
            }, function (err) {
                failCb(h, SDK_ERROR, fn, String((err && err.message) || err), empty);
            });
        });
        return ok();
    }

    api.__EXT_NATIVE__adjust_get_adid = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        return ret(rp, attributionThen("adjust_get_adid", r.u64(), function (a) { return { adid: (a && a.adid) || "" }; },
                                       { adid: "" }));
    };
    api.__EXT_NATIVE__adjust_get_attribution = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        return ret(rp, attributionThen("adjust_get_attribution", r.u64(),
                                       function (a) { return { attribution: attributionStruct(a) }; },
                                       { attribution: undefined }));
    };
    api.__EXT_NATIVE__adjust_get_advertising_id = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        return ret(rp, failCb(r.u64(), NOT_SUPPORTED, "adjust_get_advertising_id", "browsers have no advertising id", { advertising_id: "" }));
    };
    // The web's per-browser id: Adjust's web_uuid
    api.__EXT_NATIVE__adjust_get_vendor_id = function (args, len, rp, rs) {
        var fn = "adjust_get_vendor_id";
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var h = r.u64();
        if (!st.initialized) return ret(rp, failCb(h, NOT_INITIALIZED, fn, "call adjust_init first", { vendor_id: "" }));
        whenStarted(function (A) {
            if (!A) { failCb(h, SDK_ERROR, fn, st.loadFailed, { vendor_id: "" }); return; }
            withTimeout(A.waitForWebUUID()).then(function (id) { st.lastError = ""; answer(h, OK, "", { vendor_id: id || "" }); },
                function (err) { failCb(h, SDK_ERROR, fn, String((err && err.message) || err), { vendor_id: "" }); });
        });
        return ret(rp, ok());
    };
    api.__EXT_NATIVE__adjust_get_sdk_version = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        answer(r.u64(), OK, "", { sdk_version: SDK_VERSION });
        return ret(rp, ok());
    };

    api.__EXT_NATIVE__adjust_request_tracking_authorization = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        return ret(rp, failCb(r.u64(), NOT_SUPPORTED, "adjust_request_tracking_authorization", "App Tracking Transparency is iOS only",
                              { att_status: S32(-1) }));
    };
    api.__EXT_NATIVE__adjust_get_tracking_authorization_status = function (rp) { return ret(rp, -1); };
    api.__EXT_NATIVE__adjust_update_skan_conversion_value = function (args, len, rp, rs) {
        var r = new Reader(args); if (!r.ok) return ret(rp, SDK_ERROR);
        var fn = "adjust_update_skan_conversion_value", value = r.s32(); r.str(); r.bool();
        var h = r.u64();
        if (value < 0 || value > 63) return ret(rp, failCb(h, INVALID_ARGUMENT, fn, "conversion_value must be 0-63"));
        return ret(rp, failCb(h, NOT_SUPPORTED, fn, "SKAdNetwork is iOS only"));
    };

    // ExtensionCore polls this every frame: [254, u16 count, packets...]. Only the packets that fit go out; the rest
    // wait for the next frame. Never answer -size to make GML grow the buffer: in a browser, buffer_read after the
    // resize reads past the old used size and gets garbage (found in GMGameAnalytics).
    api.__EXT_NATIVE__GMAdjust_invocation_handler = function (p, len) {
        if (st.queue.length === 0) return 0;
        var ab = toArrayBuffer(p);
        if (!ab) return 0;
        var room = Math.min(len, ab.byteLength), count = 0, need = 3, k, j;
        while (count < st.queue.length && count < 65535 && need + st.queue[count].length <= room) need += st.queue[count++].length;
        if (count === 0) {   // one packet larger than the whole buffer: drop it rather than block the queue forever
            console.error("GMAdjust: a callback of " + st.queue[0].length + " bytes does not fit the " + room + "-byte buffer; dropped");
            st.queue.shift();
            return 0;
        }
        var u8 = new Uint8Array(ab);
        u8[0] = T_ARRAY; u8[1] = count & 255; u8[2] = (count >>> 8) & 255;
        var o = 3;
        for (k = 0; k < count; k++) {
            var b = st.queue[k];
            for (j = 0; j < b.length; j++) u8[o++] = b[j];
        }
        st.queue.splice(0, count);
        return need;
    };

    // GameMaker calls extension functions by their externalName as globals
    for (var name in api) {
        if (Object.prototype.hasOwnProperty.call(api, name)) window[name] = api[name];
    }
})();
