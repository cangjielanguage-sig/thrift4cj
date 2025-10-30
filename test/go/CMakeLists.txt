cmake_minimum_required(VERSION 3.16)

#
# Cross-platform CMake build for test/go subproject
# Replicates key behaviors from Automake Makefile: codegen, builds, and tests
#

project(thrift_go_tests LANGUAGES NONE)

# Allow users to point to specific executables if discovery fails
set(THRIFT_EXECUTABLE "" CACHE FILEPATH "Path to thrift compiler executable")
set(GO_EXECUTABLE "" CACHE FILEPATH "Path to go executable")

# Extra flags mirrored from Makefile variables
set(GO_BUILD_EXTRA "-buildvcs=false" CACHE STRING "Extra flags passed to 'go build' and 'go test'")
set(COMPILER_EXTRAFLAG "" CACHE STRING "Additional Thrift --gen options suffix (include leading comma if needed)")

# Discover executables if not provided
if(NOT THRIFT_EXECUTABLE)
  if(DEFINED ENV{THRIFT} AND EXISTS "$ENV{THRIFT}")
    set(THRIFT_EXECUTABLE "$ENV{THRIFT}")
  else()
    find_program(THRIFT_EXECUTABLE NAMES thrift)
  endif()
endif()

if(NOT GO_EXECUTABLE)
  # Try common locations and environment hints in addition to PATH
  set(_GO_HINTS)
  if(DEFINED ENV{GOROOT})
    list(APPEND _GO_HINTS "$ENV{GOROOT}/bin")
  endif()
  if(WIN32)
    list(APPEND _GO_HINTS
      "C:/Program Files/Go/bin"
      "C:/Program Files (x86)/Go/bin"
    )
    if(DEFINED ENV{USERPROFILE})
      list(APPEND _GO_HINTS "$ENV{USERPROFILE}/scoop/apps/go/current/bin")
    endif()
    if(DEFINED ENV{LOCALAPPDATA})
      list(APPEND _GO_HINTS "$ENV{LOCALAPPDATA}/Programs/go/bin")
    endif()
    if(DEFINED ENV{ChocolateyInstall})
      list(APPEND _GO_HINTS "$ENV{ChocolateyInstall}/bin")
    endif()
  endif()
  find_program(GO_EXECUTABLE NAMES go go.exe HINTS ${_GO_HINTS})
  unset(_GO_HINTS)
endif()

if(NOT THRIFT_EXECUTABLE)
  message(WARNING "Could not locate 'thrift' compiler. Set -DTHRIFT_EXECUTABLE=... when configuring.")
endif()
if(NOT GO_EXECUTABLE)
  message(WARNING "Could not locate 'go'. Set -DGO_EXECUTABLE=... when configuring.")
endif()

# Paths
set(GO_DIR ${CMAKE_CURRENT_LIST_DIR})
set(TEST_DIR ${CMAKE_CURRENT_LIST_DIR}/..)
set(BIN_DIR ${GO_DIR}/bin)
set(GEN_OUT_DIR ${GO_DIR}/src/gen)
file(MAKE_DIRECTORY ${BIN_DIR})

# Filter ThriftTest.thrift: remove complex map key lines (THRIFT-2063)
#[[
set(FILTER_SCRIPT ${CMAKE_CURRENT_LIST_DIR}/cmake/FilterThrift.cmake)
set(FILTERED_THRIFT ${CMAKE_CURRENT_BINARY_DIR}/ThriftTest.thrift)

add_custom_command(
  OUTPUT ${FILTERED_THRIFT}
  COMMAND ${CMAKE_COMMAND}
          -DINPUT=${TEST_DIR}/ThriftTest.thrift
          -DOUTPUT=${FILTERED_THRIFT}
          -DREGEX=list.*map.*list.*map
          -P ${FILTER_SCRIPT}
  DEPENDS ${TEST_DIR}/ThriftTest.thrift ${FILTER_SCRIPT}
  COMMENT "Filtering ThriftTest.thrift for Go generator (THRIFT-2063)"
  VERBATIM
)
#]]

# Thrift generator options (mirrors THRIFTCMD from Makefile)
set(THRIFT_GEN_OPTS
  "go:thrift_import=github.com/apache/thrift/lib/go/thrift,package_prefix=github.com/apache/thrift/test/go/src/gen/${COMPILER_EXTRAFLAG}")


message(STATUS "SVP: thrift = ${THRIFT_EXECUTABLE}")
message(STATUS "SVP: ${THRIFT_EXECUTABLE} --gen ${THRIFT_GEN_OPTS} --out ${GEN_OUT_DIR} ${TEST_DIR}/StressTest.thrift")


# Code generation target (gopath in Makefile)
add_custom_target(gopath
  COMMAND ${CMAKE_COMMAND} -E make_directory ${GEN_OUT_DIR}
  # COMMAND ${THRIFT_EXECUTABLE} -out ${GEN_OUT_DIR} --gen ${THRIFT_GEN_OPTS} ${FILTERED_THRIFT}
  COMMAND ${THRIFT_EXECUTABLE} --gen ${THRIFT_GEN_OPTS} --out ${GEN_OUT_DIR} ${TEST_DIR}/StressTest.thrift
  COMMAND ${THRIFT_EXECUTABLE} --gen ${THRIFT_GEN_OPTS} --out ${GEN_OUT_DIR} ${TEST_DIR}/ConstantsDemo.thrift
  # DEPENDS ${FILTERED_THRIFT} ${TEST_DIR}/StressTest.thrift ${TEST_DIR}/ConstantsDemo.thrift
  DEPENDS ${TEST_DIR}/StressTest.thrift ${TEST_DIR}/ConstantsDemo.thrift
  WORKING_DIRECTORY ${GO_DIR}
  COMMENT "Generating Go sources from Thrift IDL into src/gen"
  VERBATIM
)

# Build Go bins: testclient, testserver, stress
set(EXE_SUFFIX ${CMAKE_EXECUTABLE_SUFFIX})

set(TESTCLIENT_EXE ${BIN_DIR}/testclient${EXE_SUFFIX})
add_custom_command(
  OUTPUT ${TESTCLIENT_EXE}
  COMMAND ${CMAKE_COMMAND} -E make_directory ${BIN_DIR}
  COMMAND ${GO_EXECUTABLE} build ${GO_BUILD_EXTRA} -o ${TESTCLIENT_EXE} ./src/bin/testclient
  DEPENDS gopath
  WORKING_DIRECTORY ${GO_DIR}
  COMMENT "Building Go testclient"
  VERBATIM
)
add_custom_target(testclient ALL DEPENDS ${TESTCLIENT_EXE})

set(TESTSERVER_EXE ${BIN_DIR}/testserver${EXE_SUFFIX})
add_custom_command(
  OUTPUT ${TESTSERVER_EXE}
  COMMAND ${CMAKE_COMMAND} -E make_directory ${BIN_DIR}
  COMMAND ${GO_EXECUTABLE} build ${GO_BUILD_EXTRA} -o ${TESTSERVER_EXE} ./src/bin/testserver
  DEPENDS gopath
  WORKING_DIRECTORY ${GO_DIR}
  COMMENT "Building Go testserver"
  VERBATIM
)
add_custom_target(testserver ALL DEPENDS ${TESTSERVER_EXE})

set(STRESS_EXE ${BIN_DIR}/stress${EXE_SUFFIX})
add_custom_command(
  OUTPUT ${STRESS_EXE}
  COMMAND ${CMAKE_COMMAND} -E make_directory ${BIN_DIR}
  COMMAND ${GO_EXECUTABLE} build ${GO_BUILD_EXTRA} -o ${STRESS_EXE} ./src/bin/stress
  DEPENDS gopath
  WORKING_DIRECTORY ${GO_DIR}
  COMMENT "Building Go stress tool"
  VERBATIM
)
add_custom_target(stress DEPENDS ${STRESS_EXE})

# precross target (builds client and server)
add_custom_target(ThriftGoPrecross DEPENDS testclient testserver)

# Optional genmock target (requires a POSIX shell). Left available but not portable.
if(EXISTS ${GO_DIR}/genmock.sh)
  add_custom_target(genmock
    COMMAND ${CMAKE_COMMAND} -E env sh genmock.sh
    DEPENDS gopath
    WORKING_DIRECTORY ${GO_DIR}
    COMMENT "Running genmock.sh (may require a POSIX shell on Windows)"
    VERBATIM
  )
endif()

# check target: run go tests in common and generated packages
add_custom_target(go-check
  DEPENDS gopath
  COMMAND ${GO_EXECUTABLE} test -v ./src/common/...
  COMMAND ${GO_EXECUTABLE} test -v ./src/gen/...
  WORKING_DIRECTORY ${GO_DIR}
  USES_TERMINAL
  COMMENT "Running Go tests for common and generated packages"
  VERBATIM
)

# go-clean target to remove generated artifacts (approx. clean-local)
add_custom_target(go-clean
  COMMAND ${CMAKE_COMMAND} -E rm -rf
          ${GO_DIR}/src/gen
          ${GO_DIR}/src/github.com/golang
          ${GO_DIR}/src/thrift
          ${GO_DIR}/bin
          ${GO_DIR}/pkg
          ${GO_DIR}/gopath
          ${GO_DIR}/ThriftTest.thrift
  COMMENT "Removing generated Go artifacts"
  VERBATIM
)

# Helpful summary
message(STATUS "thrift: ${THRIFT_EXECUTABLE}")
message(STATUS "go: ${GO_EXECUTABLE}")
message(STATUS "GO_BUILD_EXTRA: ${GO_BUILD_EXTRA}")
message(STATUS "COMPILER_EXTRAFLAG: ${COMPILER_EXTRAFLAG}")


