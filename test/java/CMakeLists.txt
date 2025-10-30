set(_JAVA_CROSS_CMD)

if(WIN32)
  set(_JAVA_CROSS_CMD START /WAIT git-bash.exe scripts/generate-build-test.sh ${THRIFT_COMPILER})
else()
  set(_JAVA_CROSS_CMD ${CMAKE_CURRENT_SOURCE_DIR}/scripts/generate-build-test.sh ${THRIFT_COMPILER})
endif()

add_custom_target(ThriftJavaPrecross
  COMMENT "Prepare for Java crosstests"
  WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
  COMMAND ${_JAVA_CROSS_CMD}
)
