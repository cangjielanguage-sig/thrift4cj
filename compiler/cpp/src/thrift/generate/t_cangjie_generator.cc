#include "thrift/generate/cangjie/t_cangjie_generator.h"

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
  return name;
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
  string construct_name
) {
  string out_dir = get_out_dir();
  string snake_case_name = camel_case_to_snake_case(construct_name);
  string enum_filename;
  
  // Create files in src/ directory if generateCjpmTomlFile_ is true, otherwise in the root output directory
  if (generateCjpmTomlFile_) {
    enum_filename = out_dir + "/src/" + snake_case_name + ".cj";
  } else {
    enum_filename = out_dir + "/" + snake_case_name + ".cj";
  }

  file_stream.open(enum_filename.c_str());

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
        return "TType.BINARY";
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

#define CANGJIE_NAME "Cangjie 1.0.0"

std::string t_cangjie_generator::display_name() const {
  return CANGJIE_NAME;
}

THRIFT_REGISTER_GENERATOR(cangjie, CANGJIE_NAME, 
"    generateCjpmTomlFile: Generate cjpm.toml file and src directory (default: false)\n")
