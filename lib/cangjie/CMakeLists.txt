
file(GLOB_RECURSE THRIFTCANGJIE_SOURCES LIST_DIRECTORIES false
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*")

add_custom_target(ThriftCangjie ALL
    COMMENT "Building Cangie library here: ${CMAKE_CURRENT_SOURCE_DIR}/target/release/thrift4cj/"
    DEPENDS ${THRIFTCANGJIE_SOURCES}
    DEPENDS copy-thrift-compiler
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    COMMAND cjpm build
    COMMAND cjpm test --no-color --show-all-output --no-capture-output --no-progress)
