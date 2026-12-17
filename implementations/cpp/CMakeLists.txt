cmake_minimum_required(VERSION 3.16)

project(nihon_kojin_bango
  VERSION 0.1.0
  DESCRIPTION "Validate the Individual Number (My Number) of Japan"
  HOMEPAGE_URL "https://github.com/publicprojects-io/nihon-kojin-bango/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::nihon_kojin_bango to get the include path and C++17.
add_library(nihon_kojin_bango INTERFACE)
add_library(publicprojects::nihon_kojin_bango ALIAS nihon_kojin_bango)
target_include_directories(nihon_kojin_bango INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(nihon_kojin_bango INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(nihon_kojin_bango CONFIG REQUIRED) provides publicprojects::nihon_kojin_bango.
install(TARGETS nihon_kojin_bango EXPORT nihon_kojin_bango-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT nihon_kojin_bango-targets
  FILE nihon_kojin_bangoConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/nihon_kojin_bango)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_nihon_kojin_bango tests/test_nihon_kojin_bango.cpp tests/second_unit.cpp)
    target_link_libraries(test_nihon_kojin_bango PRIVATE publicprojects::nihon_kojin_bango)
    set_target_properties(test_nihon_kojin_bango PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_nihon_kojin_bango PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_nihon_kojin_bango PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_nihon_kojin_bango COMMAND test_nihon_kojin_bango)
  endif()
endif()
