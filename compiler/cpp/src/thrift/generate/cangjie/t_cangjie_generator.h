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

#include "thrift/generate/cangjie/inja.hpp"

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
   * @brief Setup indent string to 4 characters for Cangjie.
   */
  std::string indent_str() const override;

  /**
   * @brief Generates code for all constants.
   *
   * @param consts collection of constants to generate.
   */
  void generate_consts(vector<t_const*> consts) override;

  /**
   * @brief Generates code for a typedef.
   *
   * @param ttypedef type definition.
   */
  void generate_typedef(t_typedef* ttypedef) override;

  /**
   * @brief Generates code for an enumerated type.
   *
   * @param tenum enumeration definition.
   */
  void generate_enum(t_enum* tenum) override;

  /**
   * @brief Generates code for a structure.
   *
   * @param tstruct structure definition.
   */
  void generate_struct(t_struct* tstruct) override;

  /**
   * @brief Generates code for a union.
   *
   * @param tunion union definition.
   */
  void generate_union(t_struct* tunion);

  /**
   * @brief Generates code for an exception.
   *
   * @param txception exception definition.
   */
  void generate_xception(t_struct* txception) override;

  /**
   * @brief Common implementation for generating structures and exceptions.
   *
   * @param tstruct structure or exception definition.
   *
   * @param is_exception whether to generate as exception or regular struct.
   */
  void generate_struct_or_exception(t_struct* tstruct, bool is_exception);

  /**
   * @brief Generates code for a thrift service.
   *
   * @param tservice service definition.
   */
  void generate_service(t_service* tservice) override;

  std::string display_name() const override;

  /**
   * @brief Get imports for the typedef types.
   *
   * @param ttype type to analyze.
   * @param imports resulting set of imports.
   */
  void get_typedef_imports(t_type* ttype, set<string>& imports);

  /**
   * @brief Get imports for the collection of constants.
   *
   * @param consts vector of constants to analyze.
   *
   * @return vector of import strings needed.
   */
  vector<string> get_const_imports(const vector<t_const*>& consts);

  /**
   * @brief Gets the string representation of a constant expression's value.
   *
   * @param type type of the constant.
   * @param value the value of the constant.
   *
   * @return string representation of the constant value.
   */
  string get_const_value(t_type* type, t_const_value* value);

  /**
   * @brief Gets a value of a constant expression for base type (string, bool, numbers, etc.).
   *
   * @param type base type.
   * @param value the constant value to generate.
   *
   * @return string representation of the constant value.
   */
  string get_const_value_for_base_type(t_base_type* type, t_const_value* value);

  /**
   * @brief Gets a value of a constant expression for enum type (e.g., Status.ACTIVE).
   *
   * @param type enum type.
   * @param value the constant value to generate.
   *
   * @return string representation of the constant value.
   */
  string get_const_value_for_enum(t_enum* type, t_const_value* value);

  /**
   * @brief Gets a value of a constant expression for the map collection(e.g., HashMap<String,
   * Int32>([...])).
   *
   * @param type collection map type.
   * @param value the constant value to generate.
   *
   * @return string representation of the constant value.
   */
  string get_const_value_for_map_collection(t_map* type, t_const_value* value);

  /**
   * @brief Gets a value of a constant expression for the list collection (e.g.,
   * ArrayList<Int32>([...])).
   *
   * @param type collection list type.
   * @param value constant value to generate.
   *
   * @return string representation of the constant value
   */
  string get_const_value_for_list_collection(t_list* type, t_const_value* value);

  /**
   * @brief Gets a value of a constant expression for the set collection (e.g.,
   * HashSet<String>([...])).
   *
   * @param type collection set type.
   * @param value constant value to generate.
   *
   * @return string representation of the constant value.
   */
  string get_const_value_for_set_collection(t_set* type, t_const_value* value);

  /**
   * @brief Gets import classes for the structure or exception.
   *
   * @param tstruct the struct to get imports for.
   * @param is_exception whether this is an exception or regular struct.
   *
   * @return collection of classes to import.
   */
  vector<string> get_struct_or_exception_imports(t_struct* tstruct, bool is_exception);

  /**
   * @brief Gets import classes for a service based on method signatures.
   *        Collects thrift runtime types needed (TList/TSet/TMap/UUID) and
   *        parent service import if it resides in a different package.
   */
  vector<string> get_service_imports(t_service* tservice);

  /**
   * @brief Parses documentation string into lines.
   *
   * @param doc documentation string from schema.
   *
   * @return vector of documentation lines.
   */
  vector<string> parse_doc_lines(const string& doc);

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

  void create_new_source_file(ofstream_with_content_based_conditional_update& file_stream,
                              string name,
                              string entity_type);
  void generate_interface_file(const string& module_src_path);
  void generate_implementation_file(const string& module_src_path);

  string get_type_name(t_type* ttype, bool is_optional = false, bool is_forced = false);
  string get_const_type_name(t_type* ttype);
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
  string get_field_accessor_suffix(const string& field_name);
  string camel_case_to_snake_case(const string& camel_case);
  string snake_case_to_camel_case(const string& snake_case);

  std::string get_package_name();
  std::string get_template_directory();

  void generate_struct_imports(ostream& out, t_struct* tstruct, bool is_exception = false);
  string get_struct_read_method_name(t_type* type);
  string get_struct_write_method_name(t_type* type);
  string get_default_value_for_type(t_type* type);
  string capitalize_first_letter(const string& str);

  /**
   * @brief Renders Inja template with provided data.
   *
   * @param template_name name of the template file (e.g., "enum_template.cj.inja").
   * @param template_data JSON data for template rendering
   *
   * @return rendered template content as string
   */
  string render_inja_template(const string& template_name, const inja::json& template_data);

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
