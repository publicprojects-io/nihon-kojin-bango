# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(nihon_kojin_bango LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(nihon_kojin_bango STATIC src/nihon_kojin_bango.c)
target_include_directories(nihon_kojin_bango PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(nihon_kojin_bango PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_nihon_kojin_bango tests/test_nihon_kojin_bango.c)
  target_link_libraries(test_nihon_kojin_bango PRIVATE nihon_kojin_bango)
  if(NOT MSVC)
    target_compile_options(test_nihon_kojin_bango PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_nihon_kojin_bango COMMAND test_nihon_kojin_bango)
endif()
