# Project-level configuration.
cmake_minimum_required(VERSION 3.14)
project(birdnet_live LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "birdnet_live")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(VERSION 3.14...3.25)

# Define build configuration option.
get_property(IS_MULTICONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(IS_MULTICONFIG)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release"
    CACHE STRING "" FORCE)
else()
  if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Debug" CACHE
      STRING "Flutter build mode" FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
      "Debug" "Profile" "Release")
  endif()
endif()
# Define settings for the Profile build mode.
set(CMAKE_EXE_LINKER_FLAGS_PROFILE "${CMAKE_EXE_LINKER_FLAGS_RELEASE}")
set(CMAKE_SHARED_LINKER_FLAGS_PROFILE "${CMAKE_SHARED_LINKER_FLAGS_RELEASE}")
set(CMAKE_C_FLAGS_PROFILE "${CMAKE_C_FLAGS_RELEASE}")
set(CMAKE_CXX_FLAGS_PROFILE "${CMAKE_CXX_FLAGS_RELEASE}")

# Use Unicode for all projects.
add_definitions(-DUNICODE -D_UNICODE)

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_17)
  target_compile_options(${TARGET} PRIVATE /W4 /WX /wd"4100")
  target_compile_options(${TARGET} PRIVATE /EHsc)
  target_compile_definitions(${TARGET} PRIVATE "_HAS_EXCEPTIONS=0")
  target_compile_definitions(${TARGET} PRIVATE "_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS")
  target_compile_definitions(${TARGET} PRIVATE "$<$<CONFIG:Debug>:_DEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")


# ONNX Runtime for the flutter_onnxruntime plugin's Windows build.
# The plugin would download a prebuilt runtime from the microsoft/onnxruntime
# GitHub releases at configure time. That repository has been unavailable
# since November 2026, so the runtime comes from Microsoft's NuGet package
# instead and is handed to the plugin through its "system ONNX Runtime"
# variables, which it checks before it tries to download anything. The package
# is verified against a fixed hash. Keep the version equal to the ONNX Runtime
# the pinned plugin version ships on Android; see
# docs/developer/onnxruntime-pin.md.
set(ONNXRUNTIME_VERSION "1.28.0")
set(ONNXRUNTIME_NUPKG_SHA256
    "769d1d3ea8ab6cd69f737c9dd4d4462aa4ad0ccfa106eaf506efc40d7bead5db")
set(ONNXRUNTIME_ROOT "${CMAKE_BINARY_DIR}/onnxruntime-${ONNXRUNTIME_VERSION}")
set(ONNXRUNTIME_DLL "${ONNXRUNTIME_ROOT}/lib/onnxruntime.dll")

if(NOT EXISTS "${ONNXRUNTIME_DLL}"
   OR NOT EXISTS "${ONNXRUNTIME_ROOT}/lib/onnxruntime.lib"
   OR NOT EXISTS "${ONNXRUNTIME_ROOT}/include/onnxruntime_cxx_api.h")
  set(ONNXRUNTIME_NUPKG "${CMAKE_BINARY_DIR}/onnxruntime-${ONNXRUNTIME_VERSION}.nupkg")
  set(ONNXRUNTIME_UNPACK_DIR "${CMAKE_BINARY_DIR}/onnxruntime-nupkg")
  message(STATUS "Downloading ONNX Runtime ${ONNXRUNTIME_VERSION} from NuGet...")
  file(DOWNLOAD
    "https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/${ONNXRUNTIME_VERSION}/microsoft.ml.onnxruntime.${ONNXRUNTIME_VERSION}.nupkg"
    "${ONNXRUNTIME_NUPKG}"
    EXPECTED_HASH SHA256=${ONNXRUNTIME_NUPKG_SHA256}
    TLS_VERIFY ON
    STATUS ONNXRUNTIME_DOWNLOAD_STATUS)
  list(GET ONNXRUNTIME_DOWNLOAD_STATUS 0 ONNXRUNTIME_DOWNLOAD_CODE)
  if(NOT ONNXRUNTIME_DOWNLOAD_CODE EQUAL 0)
    file(REMOVE "${ONNXRUNTIME_NUPKG}")
    message(FATAL_ERROR
      "ONNX Runtime download failed: ${ONNXRUNTIME_DOWNLOAD_STATUS}")
  endif()

  # A .nupkg is a zip archive; extract only what the Windows x64 build needs.
  file(REMOVE_RECURSE "${ONNXRUNTIME_UNPACK_DIR}" "${ONNXRUNTIME_ROOT}")
  file(MAKE_DIRECTORY "${ONNXRUNTIME_UNPACK_DIR}")
  execute_process(
    COMMAND ${CMAKE_COMMAND} -E tar xf "${ONNXRUNTIME_NUPKG}"
            build/native/include runtimes/win-x64/native
    WORKING_DIRECTORY "${ONNXRUNTIME_UNPACK_DIR}"
    RESULT_VARIABLE ONNXRUNTIME_UNPACK_RESULT)
  if(NOT ONNXRUNTIME_UNPACK_RESULT EQUAL 0)
    message(FATAL_ERROR "Could not unpack ${ONNXRUNTIME_NUPKG}")
  endif()
  file(COPY "${ONNXRUNTIME_UNPACK_DIR}/build/native/include"
       DESTINATION "${ONNXRUNTIME_ROOT}")
  file(COPY "${ONNXRUNTIME_UNPACK_DIR}/runtimes/win-x64/native/onnxruntime.dll"
            "${ONNXRUNTIME_UNPACK_DIR}/runtimes/win-x64/native/onnxruntime.lib"
       DESTINATION "${ONNXRUNTIME_ROOT}/lib")
  file(REMOVE_RECURSE "${ONNXRUNTIME_UNPACK_DIR}")
  file(REMOVE "${ONNXRUNTIME_NUPKG}")
endif()

# Forced cache entries: the plugin reads these through find_library/find_path,
# which keep whatever an earlier configure cached.
set(ONNXRUNTIME_ROOT_DIR "${ONNXRUNTIME_ROOT}" CACHE PATH
    "ONNX Runtime root directory" FORCE)
set(ONNXRUNTIME_LIBRARY "${ONNXRUNTIME_ROOT}/lib/onnxruntime.lib" CACHE FILEPATH
    "ONNX Runtime library" FORCE)
set(ONNXRUNTIME_INCLUDE_DIR "${ONNXRUNTIME_ROOT}/include" CACHE PATH
    "ONNX Runtime include directory" FORCE)

# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)

# Some plugins define targets in nested CMake without calling APPLY_STANDARD_SETTINGS.
if(TARGET flutter_local_notifications_windows)
  target_compile_definitions(flutter_local_notifications_windows
    PRIVATE _SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS)
endif()

# === Installation ===
# Support files are copied into place next to the executable, so that it can
# run in place. This is done instead of making a separate bundle (as on Linux)
# so that building and running from within Visual Studio will work.
set(BUILD_BUNDLE_DIR "$<TARGET_FILE_DIR:${BINARY_NAME}>")
# Make the "install" step default, as it's required to run.
set(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)
# Keep install output in the build tree. If CMake falls back to Program Files,
# INSTALL.vcxproj fails without elevation.
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT
   OR CMAKE_INSTALL_PREFIX MATCHES "^[A-Za-z]:/Program Files( \\(x86\\))?(/|$)")
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

if(PLUGIN_BUNDLED_LIBRARIES)
  install(FILES "${PLUGIN_BUNDLED_LIBRARIES}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()

# The plugin bundles onnxruntime.dll only when it downloaded the runtime itself.
install(FILES "${ONNXRUNTIME_DLL}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

# Copy the native assets provided by the build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/windows/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)
