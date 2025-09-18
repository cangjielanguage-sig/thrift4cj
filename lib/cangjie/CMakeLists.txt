
file(GLOB_RECURSE THRIFTCANGJIE_SOURCES LIST_DIRECTORIES false
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*")

add_custom_target(ThriftCangjie ALL
    COMMENT "Building Cangie library here: ${CMAKE_CURRENT_SOURCE_DIR}/target/release/thrift4cj/"
    DEPENDS ${THRIFTCANGJIE_SOURCES}
    DEPENDS copy-thrift-compiler
    COMMAND cjpm build
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR})

if(BUILD_TESTING)
    add_test(NAME CangjieTest
        COMMAND cjpm test --no-color --show-all-output --no-capture-output --no-progress
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR})
endif()