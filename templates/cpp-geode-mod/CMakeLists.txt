cmake_minimum_required(VERSION 3.25)
project(LzTemplateMod VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_CXX_VISIBILITY_PRESET hidden)

if(NOT DEFINED ENV{GEODE_SDK})
    message(FATAL_ERROR "GEODE_SDK is not set. See environment/geode/README.md")
endif()

# List sources explicitly: a file missing from the list then fails at review
# time, instead of a stale glob silently leaving it out of the package.
add_library(${PROJECT_NAME} SHARED
    src/main.cpp
)

add_subdirectory($ENV{GEODE_SDK} ${CMAKE_CURRENT_BINARY_DIR}/geode)
setup_geode_mod(${PROJECT_NAME} DONT_INSTALL)
