cmake_minimum_required(VERSION 3.25)
project(lzcore VERSION 0.1.0 LANGUAGES CXX)

option(BUILD_SHARED_LIBS "Biblioteca compartilhada em vez de estática" OFF)
option(LZ_WERROR "Trata avisos como erro" ON)

include(GNUInstallDirs)
include(CTest)

# Avisos só valem para os nossos alvos, nunca para quem consome a biblioteca.
add_library(lz_warnings INTERFACE)
if(MSVC)
    target_compile_options(lz_warnings INTERFACE /W4 $<$<BOOL:${LZ_WERROR}>:/WX>)
else()
    target_compile_options(lz_warnings INTERFACE -Wall -Wextra -Wpedantic -Wshadow -Wconversion
        $<$<BOOL:${LZ_WERROR}>:-Werror>)
endif()

add_library(lzcore src/ring_buffer.cpp)
add_library(lz::core ALIAS lzcore)
target_compile_features(lzcore PUBLIC cxx_std_20)
target_include_directories(lzcore PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_link_libraries(lzcore PRIVATE $<BUILD_INTERFACE:lz_warnings>)
set_target_properties(lzcore PROPERTIES
    POSITION_INDEPENDENT_CODE ON
    VERSION ${PROJECT_VERSION}
    SOVERSION ${PROJECT_VERSION_MAJOR}
    WINDOWS_EXPORT_ALL_SYMBOLS ON)

add_executable(lzapp src/main.cpp)
target_link_libraries(lzapp PRIVATE lz::core lz_warnings)
# O binário instalado acha a .so ao lado, em ../lib.
if(NOT APPLE AND NOT WIN32)
    set_target_properties(lzapp PROPERTIES INSTALL_RPATH "$ORIGIN/../${CMAKE_INSTALL_LIBDIR}")
endif()

if(BUILD_TESTING)
    add_executable(ring_buffer_test tests/ring_buffer_test.cpp)
    target_link_libraries(ring_buffer_test PRIVATE lz::core lz_warnings)
    add_test(NAME ring_buffer COMMAND ring_buffer_test)
    add_test(NAME app_runs COMMAND lzapp 3)
    set_tests_properties(app_runs PROPERTIES PASS_REGULAR_EXPRESSION "7 8 9")
endif()

install(TARGETS lzcore EXPORT lzcoreTargets)
install(TARGETS lzapp)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT lzcoreTargets NAMESPACE lz:: DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/lzcore
    FILE lzcoreConfig.cmake)
