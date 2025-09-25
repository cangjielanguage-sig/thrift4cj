#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/bash-functions.sh"

project_name="[test/scripts]"

TRUSTSTORE_FILE=$REPO_ROOT/lib/java/src/crossTest/resources/.truststore
KEYSTORE_FILE=$REPO_ROOT/lib/java/src/crossTest/resources/.keystore

run_command "$project_name" "keytool" "-delete -storepass thrift -keystore $TRUSTSTORE_FILE -alias localhost"
run_command "$project_name" "keytool" "-importcert -storepass thrift -noprompt -keystore $TRUSTSTORE_FILE -alias localhost --file $REPO_ROOT/test/keys/server.crt"
run_command "$project_name" "keytool" "-importkeystore -storepass thrift -srcstorepass thrift -noprompt -keystore $KEYSTORE_FILE -srcstoretype pkcs12 -srckeystore $REPO_ROOT/test/keys/server.p12"

#TODO: Obsolete - not required, the updated truststore and keystore file were updated and commited to the repository

# keysDir="$REPO_ROOT/test/keys"
# keysDirCangjie="$REPO_ROOT/test/cangjie/keys"
# truststoreFile="$REPO_ROOT/lib/java/src/crossTest/resources/.truststore"
# keystoreFile="$REPO_ROOT/lib/java/src/crossTest/resources/.keystore"
# tutorialResDir="$REPO_ROOT/lib/java/test/resources"
# tutorialTruststore="$tutorialResDir/.truststore"
# tutorialKeystore="$tutorialResDir/.keystore"

# create_directory "$project_name" "$keysDir"
# create_directory "$project_name" "$keysDirCangjie"
# create_directory "$project_name" "$tutorialResDir"

# pushd "$keysDirCangjie" >/dev/null
#     rm -f server.{crt,key} client.{crt,key} client_v3.{crt,key} CA.pem
# popd >/dev/null

# remove_file "$project_name" "$truststoreFile"
# remove_file "$project_name" "$keystoreFile"
# remove_file "$project_name" "$tutorialTruststore"
# remove_file "$project_name" "$tutorialKeystore"

# # Reuse the checked-in keys and certificates for Cangjie tests
# pushd "$keysDir" >/dev/null
#     cp server.{crt,key} client.{crt,key} client_v3.{crt,key} CA.pem "$keysDirCangjie"/
# popd >/dev/null

# keytool -importcert -storepass thrift -storetype JKS -noprompt -keystore "$truststoreFile" -alias localhost --file "$keysDir/CA.pem"
# keytool -importkeystore -deststoretype JKS -storepass thrift -srcstorepass thrift -keystore "$keystoreFile" -srcstoretype PKCS12 -srckeystore "$keysDir/server.p12"
# cp "$truststoreFile" "$tutorialTruststore"
# cp "$keystoreFile" "$tutorialKeystore"
