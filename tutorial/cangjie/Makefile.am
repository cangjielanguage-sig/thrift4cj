#
# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements. See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership. The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License. You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied. See the License for the
# specific language governing permissions and limitations
# under the License.
#

SUBDIRS = .

THRIFT = $(top_builddir)/compiler/cpp/thrift

clean-local:
	$(CJPM) clean

all-local:
	$(CJPM) build

check-local:
	$(CJPM) test --no-color --show-all-output --no-capture-output --no-progress

tutorial: all-local
	@echo "Cangjie tutorial executable is at: target/release/bin/main"
	@echo ""
	@echo "Available targets:"
	@echo "  tutorial-socket-server - Run socket server on localhost:9090"
	@echo "  tutorial-socket-client - Run socket client connecting to localhost:9090"  
	@echo "  tutorial-http-server   - Run HTTP server on localhost:8080"
	@echo "  tutorial-http-client   - Run HTTP client connecting to localhost:8080"
	@echo ""

tutorial-socket-server: all-local
    $(CJPM) run --run-args="--type server --host localhost --port 9090"

tutorial-socket-client: all-local
    $(CJPM) run --run-args="--type client --host localhost --port 9090"

tutorial-http-server: all-local
    $(CJPM) run --run-args="--type http-server --host localhost --port 9090"

tutorial-http-client: all-local
    $(CJPM) run --run-args="--type http-client --host localhost --port 9090"

EXTRA_DIST = \
	cjpm.toml \
	cjpm.lock \
	src \
	scripts
