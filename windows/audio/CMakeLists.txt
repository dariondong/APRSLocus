cmake_minimum_required(VERSION 3.14)
project(aprslocus_audio LANGUAGES CXX)

add_library(aprslocus_audio SHARED
  "wasapi_audio.cpp"
  "wasapi_audio.h"
)

target_compile_features(aprslocus_audio PRIVATE cxx_std_17)
target_compile_definitions(aprslocus_audio PRIVATE
  UNICODE
  _UNICODE
  NOMINMAX
  WIN32_LEAN_AND_MEAN
)
target_include_directories(aprslocus_audio PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(aprslocus_audio PRIVATE
  ole32
  uuid
  mmdevapi
)

# Put the DLL next to aprslocus.exe both in the build tree (flutter run) and
# in the installed bundle (flutter build windows / package).
set_target_properties(aprslocus_audio PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/runner"
)

install(TARGETS aprslocus_audio
  RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime
)
