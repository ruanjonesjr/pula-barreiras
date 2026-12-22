# SPDX-FileCopyrightText: Copyright 2025 crueter
# SPDX-License-Identifier: LGPL-3.0-or-later

## UseLTO ##

# Enable Interprocedural Optimization (LTO).
# Self-explanatory.

set(ENABLE_LTO_DEFAULT OFF)
if (ANDROID)
    # Android builds benefit from whole-program optimization; keep other
    # platforms on their existing default.
    set(ENABLE_LTO_DEFAULT ON)
endif()
option(ENABLE_LTO "Enable Link-Time Optimization (LTO)" ${ENABLE_LTO_DEFAULT})

if (ANDROID AND CMAKE_ANDROID_ARCH_ABI STREQUAL "arm64-v8a")
    # The Mali target is ARM64. Apply -O3 only to optimized Android builds;
    # do not force ARMv8.2/FP16 instructions unsupported by every ARM64 device.
    add_compile_options($<$<AND:$<CONFIG:Release>,$<COMPILE_LANGUAGE:C,CXX>>:-O3>)
endif()

if (ENABLE_LTO)
    include(CheckIPOSupported)
    check_ipo_supported(RESULT COMPILER_SUPPORTS_LTO)
    if(NOT COMPILER_SUPPORTS_LTO)
        message(FATAL_ERROR
        "Your compiler does not support interprocedural optimization"
        " (IPO). Disable ENABLE_LTO and try again.")
    endif()
    set(CMAKE_POLICY_DEFAULT_CMP0069 NEW)
    set(CMAKE_INTERPROCEDURAL_OPTIMIZATION ${COMPILER_SUPPORTS_LTO})
endif()
