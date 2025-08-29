/*
 * Licensed to the Apache Software Foundation (ASF) under one
 * or more contributor license agreements. See the NOTICE file
 * distributed with this work for additional information
 * regarding copyright ownership. The ASF licenses this file
 * to you under the Apache License, Version 2.0 (the
 * "License"); you may not use this file except in compliance
 * with the License. You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing,
 * software distributed under the License is distributed on an
 * "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
 * KIND, either express or implied. See the License for the
 * specific language governing permissions and limitations
 * under the License.
 */

#ifndef T_CANGJIE_GENERATOR_H
#define T_CANGJIE_GENERATOR_H

#include <iostream>
#include <set>
#include <sstream>
#include <stdlib.h>
#include <string>
#include <sys/stat.h>
#include <vector>

#include "thrift/generate/t_oop_generator.h"
#include "thrift/platform.h"

using std::map;
using std::ostream;
using std::ostringstream;
using std::set;
using std::string;
using std::stringstream;
using std::vector;

/**
 * @brief Cangjie code generator.
 */
class t_cangjie_generator : public t_oop_generator {
public:
  t_cangjie_generator(t_program* program,
                      const map<string, string>& parsed_options,
                      const string& option_string)
    : t_oop_generator(program) {
    (void)option_string;
    std::map<std::string, std::string>::const_iterator iter;
    
    update_keywords_for_validation();
    out_dir_base_ = "gen-cangjie";
    
    // Initialize default values
    generateCjpmTomlFile_ = false;
    
    // Process parsed options
    for (iter = parsed_options.begin(); iter != parsed_options.end(); ++iter) {
      if (iter->first.compare("generateCjpmTomlFile") == 0) {
        generateCjpmTomlFile_ = true;
      } else {
        throw "unknown option cangjie:" + iter->first;
      }
    }
  }

  /**
   * @brief Initialize generator.
   *
   * @details This member function is called at the beginning of code generation.
   */
  void init_generator() override;

  /**
   * @brief Close generator.
   *
   * @details This member function is called at the end of code generation.
   */
  void close_generator() override;

  /**
   * @brief Setup indent string.
   *
   * @details Setup indent string to 4 characters for Cangjie.
   */
	std::string indent_str() const override;

  void generate_consts(vector<t_const*> consts) override;

  /**
   * @brief Generates a typedef.
   * @param ttypedef The type definition
   */
  void generate_typedef(t_typedef* ttypedef) override;

  /**
   * @brief Generates code for an enumerated type.
   * @param tenum The enumeration
   */
  void generate_enum(t_enum* tenum) override;

  /**
   * @brief Generates a struct definition for a thrift data type.
   * @param tstruct The struct definition
   */
  void generate_struct(t_struct* tstruct) override;

  void generate_xception(t_struct* txception) override;
  
  /**
   * @brief Common implementation for generating both structs and exceptions.
   * @param tstruct The struct definition
   * @param is_exception Whether to generate as exception or regular struct
   */
  void generate_struct_or_exception(t_struct* tstruct, bool is_exception);

  /**
   * @brief Generates a thrift service.
   * @param tservice The service definition
   */
  void generate_service(t_service* tservice) override;

  std::string display_name() const override;

  void render_const_value(ostream& out, t_type* type, t_const_value* value);
  
  void generate_doc_comment(ostream& out, t_doc* tdoc);

  string function_result_helper_struct_type(t_service* tservice, t_function* tfunction);
  string function_args_helper_struct_type(t_service* tservice, t_function* tfunction);
  void generate_function_helpers(t_service* tservice, t_function* tfunction);

  /**
   * Helper rendering functions
   */
  string get_package_name(const t_program* program);
  string get_package_declaration();
  string declare_property(t_field* tfield, bool is_private);
  string function_signature(t_function* tfunction);
  string async_function_signature(t_function* tfunction);

  string argument_list(t_struct* tstruct, string protocol_name, bool is_internal);
  string get_type_enum_value(t_type* ttype);
  string maybe_escape_identifier(const string& identifier);

private:
  std::string get_module_name(const t_program* program);
  void generate_cjpm_toml_file(const string& module_path);
  std::string get_toml_file_content();

  void create_new_source_file(
    ofstream_with_content_based_conditional_update& file_stream,
    string name);
  void generate_interface_file(const string& module_src_path);
  void generate_implementation_file(const string& module_src_path);

  string get_type_name(t_type* ttype, bool is_optional = false, bool is_forced = false);
  string get_base_type_name(t_base_type* tbase);

  void block_open(ostream& out) {
    out << " {" << '\n';
    indent_up();
  }

  void block_close(ostream& out, bool end_line = true) {
    indent_down();
    indent(out) << "}";
    if (end_line)
      out << '\n';
  }

  void reset_indent();
  string scope_up();
  string scope_down();
  string normalize_name(string name);
  string camel_case_to_snake_case(const string& camel_case);

  void generate_enum_imports(ostream& out, t_enum* tenum);
  void generate_enum_declaration(ostream& out, t_enum* tenum);
  void generate_enum_values(ostream& out, t_enum* tenum);
  void generate_enum_methods(ostream& out, t_enum* tenum);

  void generate_package_declaration(ostream& out);
  void generate_struct_imports(ostream& out, t_struct* tstruct, bool is_exception = false);
  void generate_struct_declaration(ostream& out, t_struct* tstruct, bool is_exception = false);
  void generate_struct_fields(ostream& out, t_struct* tstruct);
  void generate_struct_default_constructor(ostream& out, t_struct* tstruct);
  void generate_struct_constructor(ostream& out, t_struct* tstruct);
  void generate_struct_equals_operator(ostream& out, t_struct* tstruct);
  void generate_struct_hashcode_method(ostream& out, t_struct* tstruct);
  void generate_struct_read_method(ostream& out, t_struct* tstruct);
  void generate_struct_write_method(ostream& out, t_struct* tstruct);
  string get_struct_read_method_name(t_type* type);
  string get_struct_write_method_name(t_type* type);

  string constants_declarations_;

  ofstream_with_content_based_conditional_update f_toml_;
  ofstream_with_content_based_conditional_update f_decl_;
  ofstream_with_content_based_conditional_update f_impl_;

  // Configuration options
  bool generateCjpmTomlFile_;

protected:
  std::set<std::string> lang_keywords_for_validation() const override { return {}; }
};

#endif // T_CANGJIE_GENERATOR_H
