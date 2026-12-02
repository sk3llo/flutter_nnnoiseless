# The Flutter tooling requires that developers have a version of Visual Studio
# installed that includes CMake 3.14 or later. You should not increase this
# version, as doing so will cause the plugin to fail to compile for some
# customers of the plugin.
cmake_minimum_required(VERSION 3.14)

# Project-level configuration.
set(PROJECT_NAME "rust_lib_flutter_nnnoiseless")
project(${PROJECT_NAME} LANGUAGES CXX)

include("../cargokit/cmake/cargokit.cmake")
apply_cargokit(${PROJECT_NAME} ../rust rust_lib_flutter_nnnoiseless "")

# List of absolute paths to libraries that should be bundled with the plugin.
# Flutter reads `<plugin name>_bundled_libraries`, so this must be named after
# the plugin (flutter_nnnoiseless), not the Rust library. The DLL keeps its
# own name: the Dart side loads rust_lib_flutter_nnnoiseless.dll.
set(flutter_nnnoiseless_bundled_libraries
  "${${PROJECT_NAME}_cargokit_lib}"
  PARENT_SCOPE
)
