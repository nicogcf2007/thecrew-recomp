# thecrew - ReXGlue Recompiled Project
#
# The SDK package provides rexglue_project and the rexglue_setup_* functions.

cmake_minimum_required(VERSION 3.25)
project(thecrew LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if (REXSDK_DIR)
  add_subdirectory("${REXSDK_DIR}" rexglue-sdk)
else ()
  find_package(rexglue 0.15.0 REQUIRED CONFIG)
endif ()
rexglue_project(thecrew OUTPUT_DIR generated/default)

# Host sources. src/main.cpp stays on the executable.
set(THECREW_HOST_SOURCES src/thecrew_hooks.cpp)

# OBJECT and never STATIC, an archive drops the REX_EXPORT symbols.
add_library(thecrew_common OBJECT ${THECREW_HOST_SOURCES})
rexglue_setup_host_library(thecrew_common)

if (WIN32)
  add_executable(thecrew WIN32 src/main.cpp)
else ()
  add_executable(thecrew src/main.cpp)
endif ()

rexglue_setup_target(thecrew)
target_link_libraries(thecrew PRIVATE thecrew_common)
