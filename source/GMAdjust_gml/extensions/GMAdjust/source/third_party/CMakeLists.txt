cmake_minimum_required(VERSION 3.18)

# Usage requirements the main target links to
add_library(ext_third_party INTERFACE)
set(_EXT_TP_RUNTIME_DLLS "")

# =============================================================================
# iOS: compile against Adjust's Objective-C headers (AdjustSdk.framework).
# The xcframework is NOT linked or shipped here: a game gets Adjust from CocoaPods (the extension's
# <YYIosCocoaPods> injection, pod 'Adjust' pinned to the same version). Only the headers are needed.
# Get it with tools/mac/fetch_adjust_ios.sh (AdjustSdk-iOS-tvOS-Static xcframework from the ios_sdk GitHub release).
# extgen's package step re-runs configure without -D values, so the default path is the one that is used.
# =============================================================================
if(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  set(EXT_TP_ADJUST_XCFRAMEWORK "${CMAKE_CURRENT_LIST_DIR}/AdjustSdk.xcframework"
      CACHE PATH "AdjustSdk.xcframework (ios_sdk release asset), used for its headers only")
  if(CMAKE_OSX_SYSROOT MATCHES "simulator")
    set(_adj_slices "ios-arm64_x86_64-simulator;ios-arm64-simulator")
  else()
    set(_adj_slices "ios-arm64")
  endif()
  set(_adj_slice "")
  foreach(_s IN LISTS _adj_slices)
    if(EXISTS "${EXT_TP_ADJUST_XCFRAMEWORK}/${_s}/AdjustSdk.framework/Headers/Adjust.h")
      set(_adj_slice "${EXT_TP_ADJUST_XCFRAMEWORK}/${_s}")
      break()
    endif()
  endforeach()
  if(NOT _adj_slice)
    message(FATAL_ERROR
      "[third_party] AdjustSdk.framework not found for ${CMAKE_OSX_SYSROOT}.\n"
      "Searched: ${EXT_TP_ADJUST_XCFRAMEWORK}/{${_adj_slices}}/AdjustSdk.framework\n"
      "Run tools/mac/fetch_adjust_ios.sh, or set EXT_TP_ADJUST_XCFRAMEWORK to an AdjustSdk.xcframework.")
  endif()
  message(STATUS "[third_party] Adjust headers: ${_adj_slice}")
  target_compile_options(ext_third_party INTERFACE "-F${_adj_slice}")
endif()

set(EXT_TP_RUNTIME_DLLS "${_EXT_TP_RUNTIME_DLLS}" PARENT_SCOPE)
