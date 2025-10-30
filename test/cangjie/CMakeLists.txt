cmake_minimum_required(VERSION 3.16)

if(NOT DEFINED ENV{CANGJIE_STDX_PATH})
  message(FATAL_ERROR "CANGJIE_STDX_PATH is not set")
endif()

file(GLOB_RECURSE THRIFTCANGJIE_CROSSTEST_SOURCES LIST_DIRECTORIES false
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*")

set(COPY_DLL_FOR_WINDOWS)

if(WIN32)
  set(COPY_DLL_FOR_WINDOWS -E copy_directory_if_different $ENV{CANGJIE_STDX_PATH}/windows_x86_64_llvm/dynamic/stdx/ ${CMAKE_CURRENT_SOURCE_DIR}/target/release/bin/)
else()
# No-op CMake command for non-Windows paltforms
  set(COPY_DLL_FOR_WINDOWS -E true)
endif()

add_custom_target(ThriftCangjiePrecross
    COMMENT "Prepare Cangjie crosstests"
    DEPENDS ${THRIFTCANGJIE_CROSSTEST_SOURCES}
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    COMMAND ${THRIFT_COMPILER} --gen cangjie --out ${CMAKE_CURRENT_SOURCE_DIR}/src ${CMAKE_SOURCE_DIR}/test/ThriftTest.thrift
    COMMAND cjpm build -i
    COMMAND ${CMAKE_COMMAND} ${COPY_DLL_FOR_WINDOWS}
)
