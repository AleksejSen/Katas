cmake_minimum_required(VERSION 3.24)
project(KataExercises CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Generate compile_commands.json for clangd
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Default to Debug so the Debug flags below actually apply
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
endif()

# Compiler flags
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall -Wextra -Wpedantic")
set(CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} -g -O0")
set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} -O3 -DNDEBUG")

# CLI11: use an installed package if available, otherwise fetch it
include(FetchContent)
FetchContent_Declare(
  CLI11
  GIT_REPOSITORY https://github.com/CLIUtils/CLI11.git
  GIT_TAG v2.4.1
  GIT_SHALLOW TRUE
  FIND_PACKAGE_ARGS 2.4
)
FetchContent_MakeAvailable(CLI11)

find_package(Threads REQUIRED)

# Every kata_*.cpp becomes its own executable
file(GLOB KATA_FILES CONFIGURE_DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/kata_*.cpp)

foreach(kata ${KATA_FILES})
  get_filename_component(kata_name ${kata} NAME_WE)
  add_executable(${kata_name} ${kata})
endforeach()

target_link_libraries(kata_arg_parsing PRIVATE CLI11::CLI11)
target_link_libraries(kata_threading PRIVATE Threads::Threads)
