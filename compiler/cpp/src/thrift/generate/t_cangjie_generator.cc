#include "thrift/generate/cangjie/t_cangjie_generator.h"
#include <algorithm>

std::string t_cangjie_generator::get_package_name() {
  std::string cangjie_namespace = program_->get_namespace("cangjie");
  if (!cangjie_namespace.empty()) {
    return cangjie_namespace;
  }
  return program_->get_name();
}

std::string t_cangjie_generator::indent_str() const {
  return "    ";
}

void t_cangjie_generator::reset_indent() {
  while (indent_count() > 0) {
    indent_down();
  }
}

string t_cangjie_generator::scope_up() {
  indent_up();
  return " {\n";
}

string t_cangjie_generator::scope_down() {
  indent_down();
  return indent() + "}" + "\n";
}

string t_cangjie_generator::normalize_name(string name) {
  string lowercase_name = name;
  std::transform(lowercase_name.begin(), lowercase_name.end(), lowercase_name.begin(), ::tolower);

  if (lowercase_name == "type") {
    return "`type`";
  }
  return name;
}

string t_cangjie_generator::get_field_accessor_suffix(const string& field_name) {
  string lowercase_name = field_name;
  std::transform(lowercase_name.begin(), lowercase_name.end(), lowercase_name.begin(), ::tolower);

  if (lowercase_name == "type") {
    return "Type";
  }
  return capitalize_first_letter(field_name);
}

string t_cangjie_generator::camel_case_to_snake_case(const string& camel_case) {
  if (camel_case.empty()) {
    return camel_case;
  }

  string result;
  result.reserve(camel_case.length() * 2); // Reserve space to avoid multiple allocations

  for (size_t i = 0; i < camel_case.length(); ++i) {
    char c = camel_case[i];

    // If current character is uppercase and not the first character,
    // add underscore before it
    if (i > 0 && isupper(c)) {
      result += '_';
    }

    // Convert to lowercase and add to result
    result += tolower(c);
  }

  return result;
}

void t_cangjie_generator::create_new_source_file(
    ofstream_with_content_based_conditional_update& file_stream,
    string construct_name,
    string entity_type) {
  string out_dir = get_out_dir();
  string snake_case_name = camel_case_to_snake_case(construct_name);
  string filename;

  // Add entity_type suffix only if the requested entity name ends with "_test".
  // This will prevent the file to be threated as a test file by Cangjie compiler.
  auto is_test_file = snake_case_name.length() >= 5
                      && snake_case_name.substr(snake_case_name.length() - 5) == "_test";
  auto file_suffix = is_test_file ? "_" + entity_type : "";

  // Create files in src/ directory if generateCjpmTomlFile option is set in the command line,
  // otherwise in the root output directory
  if (generateCjpmTomlFile_) {
    filename = out_dir + "/src/" + snake_case_name + file_suffix + ".cj";
  } else {
    filename = out_dir + "/" + snake_case_name + file_suffix + ".cj";
  }

  file_stream.open(filename.c_str());

  file_stream << autogen_comment() << "\n";
}

/**
 * Converts type to a Cangjie TType enum value.
 */
string t_cangjie_generator::get_type_enum_value(t_type* type) {
  type = get_true_type(type);

  if (type->is_base_type()) {
    auto tbase = ((t_base_type*)type)->get_base();
    switch (tbase) {
    case t_base_type::TYPE_VOID:
      throw "NO T_VOID CONSTRUCT";
    case t_base_type::TYPE_STRING:
      if (((t_base_type*)type)->is_binary()) {
        return "TType.STRING";
      } else {
        return "TType.STRING";
      }
    case t_base_type::TYPE_BOOL:
      return "TType.BOOL";
    case t_base_type::TYPE_I8:
      return "TType.BYTE";
    case t_base_type::TYPE_I16:
      return "TType.I16";
    case t_base_type::TYPE_I32:
      return "TType.I32";
    case t_base_type::TYPE_I64:
      return "TType.I64";
    case t_base_type::TYPE_DOUBLE:
      return "TType.DOUBLE";
    case t_base_type::TYPE_UUID:
      return "TType.UUID";
    default:
      throw "compiler error: unhandled base type " + t_base_type::t_base_name(tbase);
    }
  } else if (type->is_enum()) {
    return "TType.I32";
  } else if (type->is_struct() || type->is_xception()) {
    return "TType.STRUCT";
  } else if (type->is_map()) {
    return "TType.MAP";
  } else if (type->is_set()) {
    return "TType.SET";
  } else if (type->is_list()) {
    return "TType.LIST";
  }

  throw "INVALID TYPE IN type_to_enum: " + type->get_name();
}

std::string t_cangjie_generator::get_template_directory() {
  // Template is in the same directory as the generator source
  // We'll use __FILE__ to get the current source file path and extract directory
  std::string current_file = __FILE__;
  size_t last_slash = current_file.find_last_of("/\\");
  if (last_slash != std::string::npos) {
    return current_file.substr(0, last_slash + 1) + "cangjie/inja_templates/";
  }
  return "./cangjie/inja_templates/";
}

string t_cangjie_generator::render_inja_template(const string& template_name,
                                                 const inja::json& template_data) {
  auto template_path = get_template_directory() + template_name;
  inja::Environment env;
  return env.render_file(template_path, template_data);
}

#define CANGJIE_NAME "Cangjie 1.0.0"

std::string t_cangjie_generator::display_name() const {
  return CANGJIE_NAME;
}

THRIFT_REGISTER_GENERATOR(
    cangjie,
    CANGJIE_NAME,
    "    generateCjpmTomlFile: Generate cjpm.toml file and src directory (default: false)\n")
