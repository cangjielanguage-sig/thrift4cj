
file(GLOB_RECURSE THRIFTCANGJIE_TUTORIAL_SOURCES LIST_DIRECTORIES false
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*")

add_custom_target(ThriftCangjieTutorial ALL
    COMMENT "Build Cangjie tutorial app"
    DEPENDS ${THRIFTCANGJIE_TUTORIAL_SOURCES}
    DEPENDS ThriftCangjie
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    COMMAND ${THRIFT_COMPILER} --gen cangjie --out ${CMAKE_CURRENT_SOURCE_DIR}/src ${CMAKE_SOURCE_DIR}/tutorial/shared.thrift
    COMMAND ${THRIFT_COMPILER} --gen cangjie --out ${CMAKE_CURRENT_SOURCE_DIR}/src ${CMAKE_SOURCE_DIR}/tutorial/tutorial.thrift
    COMMAND cjpm build
    COMMAND cjpm test --no-color --show-all-output --no-capture-output --no-progress)
