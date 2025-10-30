
file(GLOB_RECURSE THRIFTCANGJIE_BENCHMARK_SOURCES LIST_DIRECTORIES false
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*")

add_custom_target(ThriftCangjieBenchmark
    COMMENT "Build and run Cangjie lib benchmarks"
    DEPENDS ${THRIFTCANGJIE_BENCHMARK_SOURCES}
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    COMMAND ${THRIFT_COMPILER} --gen cangjie --out ${CMAKE_CURRENT_SOURCE_DIR}/src ${CMAKE_CURRENT_SOURCE_DIR}/benchmark.thrift
    COMMAND cjpm build -i
    COMMAND cjpm run
    COMMAND cjpm bench)
