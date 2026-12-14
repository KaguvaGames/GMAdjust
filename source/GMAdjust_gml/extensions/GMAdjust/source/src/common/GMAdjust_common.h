// GMAdjust: helpers shared by the desktop stubs (src/native) and the iOS implementation (src/ios).
// Include it after the generated header (it uses gm::wire from code_gen/core).
#pragma once

#include <cstdint>
#include <mutex>
#include <optional>
#include <string>
#include <utility>

#include "core/GMExtWire.h"

#define GMADJUST_VERSION "1.0.0"

namespace gmadj
{
    // AdjustStatus values, as plain ints for the payload structs
    constexpr std::int32_t kOk = 0;
    constexpr std::int32_t kNotInitialized = -1;
    constexpr std::int32_t kNotSupported = -2;
    constexpr std::int32_t kInvalidArgument = -3;
    constexpr std::int32_t kAlreadyInitialized = -4;
    constexpr std::int32_t kNoActivity = -5;
    constexpr std::int32_t kBusy = -6;
    constexpr std::int32_t kSdkError = -100;

    // The text adjust_get_last_error returns. Written by every call that fails (cleared by the ones that succeed)
    inline std::mutex& last_error_mutex()
    {
        static std::mutex m;
        return m;
    }

    inline std::string& last_error_storage()
    {
        static std::string s;
        return s;
    }

    inline void set_last_error(std::string text)
    {
        std::lock_guard<std::mutex> lock(last_error_mutex());
        last_error_storage() = std::move(text);
    }

    inline std::string last_error()
    {
        std::lock_guard<std::mutex> lock(last_error_mutex());
        return last_error_storage();
    }

    // The three fields every one-shot callback result starts with
    inline gm::wire::StructStream make_result(std::int32_t status, const std::string& message)
    {
        gm::wire::StructStream s;
        s.add("success", status == kOk);
        s.add("status", status);
        s.add("error_message", message);
        return s;
    }

    inline gm::wire::StructStream ok_result()
    {
        set_last_error(std::string());
        return make_result(kOk, std::string());
    }

    // Records the error and returns a failure result for it
    inline gm::wire::StructStream fail_result(std::int32_t status, const std::string& message)
    {
        set_last_error(message);
        return make_result(status, message);
    }

    inline void add_undefined(gm::wire::StructStream& s, const char* key)
    {
        s.addKeyValue(key, std::optional<double>());
    }
}
