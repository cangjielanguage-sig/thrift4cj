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

CJPM_WRAPPER = $(top_srcdir)/scripts/cangjie/cjpm-wrapper.sh $(CJPM)

THRIFT = $(top_builddir)/compiler/cpp/thrift

all-local:
	$(CJPM_WRAPPER) build -i

install-exec-hook:
	mkdir -p $(DESTDIR)$(CANGJIE_PREFIX)
	cp -r target/$(CANGJIE_TARGET)/* $(DESTDIR)$(CANGJIE_PREFIX)/

clean-local:
	$(CJPM_WRAPPER) clean

check-local:
	$(CJPM_WRAPPER) test -i --no-color --show-all-output --no-capture-output --no-progress

EXTRA_DIST = \
	scripts
