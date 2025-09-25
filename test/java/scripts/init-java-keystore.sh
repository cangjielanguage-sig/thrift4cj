#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/bash-functions.sh" # Load common functions

project_name="[test/scripts]"

TRUSTSTORE_FILE=$REPO_ROOT/lib/java/src/crossTest/resources/.truststore
KEYSTORE_FILE=$REPO_ROOT/lib/java/src/crossTest/resources/.keystore

run_command "$project_name" "keytool" "-delete -storepass thrift -keystore $TRUSTSTORE_FILE -alias localhost"
run_command "$project_name" "keytool" "-importcert -storepass thrift -noprompt -keystore $TRUSTSTORE_FILE -alias localhost --file $REPO_ROOT/test/keys/server.crt"
run_command "$project_name" "keytool" "-importkeystore -storepass thrift -srcstorepass thrift -noprompt -keystore $KEYSTORE_FILE -srcstoretype pkcs12 -srckeystore $REPO_ROOT/test/keys/server.p12"
