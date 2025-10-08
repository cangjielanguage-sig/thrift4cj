#include "thrift/generate/cangjie/t_cangjie_generator.h"
#include <algorithm>
#include <sstream>

std::string t_cangjie_generator::get_package_name() {
  return get_package_name(program_);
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

// Cangjie keywords and built-in identifiers (case-sensitive).
// Source of truth: Cangjie compiler Tokens list
//   cangjie_compiler/include/cangjie/Lex/Tokens.inc (literal column)
static const char* keywords[] = {
    // Built-in types
    "Int8", "Int16", "Int32", "Int64", "IntNative", "UInt8", "UInt16", "UInt32", "UInt64",
    "UIntNative", "Float16", "Float32", "Float64", "Rune", "Bool", "Nothing", "Unit", "VArray",
    "This",

    // Keywords
    "package", "import", "class", "interface", "func", "macro", "quote", "let", "var", "const",
    "type", "init", "this", "super", "if", "else", "case", "try", "catch", "finally", "for", "do",
    "while", "throw", "return", "continue", "break", "in", "match", "where", "extend", "with",
    "prop", "static", "public", "private", "internal", "protected", "override", "redef", "abstract",
    "sealed", "open", "foreign", "inout", "mut", "unsafe", "operator", "spawn", "synchronized",
    "struct", "enum", "is", "as", "main"};

static bool is_cangjie_keyword(const std::string& id) {
  for (const char* kw : keywords) {
    if (id == kw)
      return true;
  }
  return false;
}

// Escape identifier if it's a Cangjie keyword (case-sensitive check).
string t_cangjie_generator::maybe_escape_identifier(const string& identifier) {
  if (is_cangjie_keyword(identifier)) {
    return "`" + identifier + "`";
  }
  return identifier;
}

string t_cangjie_generator::get_safe_type_identifier(const string& identifier) {
  // Always prefix user-defined types with 'Thrift_' to avoid collisions with
  // built-ins and std/core. Collections (TMap/TList/TSet) are handled elsewhere
  // and are not passed here.
  std::string prefixed = std::string("Thrift_") + identifier;
  return maybe_escape_identifier(prefixed);
}

// Normalizes identifiers for use as variable/field/method names:
// preserve original casing, only wrap Cangjie keywords in backticks.
string t_cangjie_generator::normalize_name(string name) {
  return maybe_escape_identifier(name);
}

string t_cangjie_generator::get_safe_member_name(const string& name) {
  // Use f_ prefix for all backing fields to avoid collisions with methods
  // (e.g., write, compare, toString, etc.).
  return std::string("f_") + name;
}

string t_cangjie_generator::snake_case_to_camel_case(const string& snake_case) {
  if (snake_case.empty()) {
    return snake_case;
  }

  // Check if this is already camelCase (no underscores, has mixed case)
  bool has_underscores = snake_case.find('_') != string::npos;

  if (!has_underscores) {
    // Already camelCase, just ensure first letter is capitalized
    string result = snake_case;
    result[0] = toupper(result[0]);
    return result;
  }

  // Convert snake_case to CamelCase
  string result;
  result.reserve(snake_case.length());

  bool capitalize_next = true; // First letter should be capitalized
  for (size_t i = 0; i < snake_case.length(); ++i) {
    char c = snake_case[i];

    if (c == '_') {
      capitalize_next = true; // Next letter after underscore should be capitalized
    } else {
      if (capitalize_next) {
        result += toupper(c);
        capitalize_next = false;
      } else {
        result += tolower(c);
      }
    }
  }

  return result;
}

string t_cangjie_generator::get_field_accessor_suffix(const string& field_name) {
  return snake_case_to_camel_case(field_name);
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
      // Avoid doubling separators when we already appended an underscore (e.g. prefix_)
      if (!result.empty() && result.back() != '_') {
        result += '_';
      }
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

  // Base directory (module root or module/src for cjpm projects)
  std::string base_dir = out_dir;
  if (generateCjpmTomlFile_) {
    base_dir += "/src";
  }

  // Build subdirectory path from cangjie namespace beyond the root package
  // Example: gen_test.structs.extra -> subpath "structs/extra"
  std::string full_pkg = get_package_name(program_); // lowercase full namespace or program name
  std::string sub_path;
  {
    // split by '.' and skip the first component
    size_t start = 0;
    size_t dot = full_pkg.find('.');
    // skip root
    if (dot != std::string::npos) {
      start = dot + 1;
      while (start < full_pkg.size()) {
        size_t next = full_pkg.find('.', start);
        std::string part = (next == std::string::npos) ? full_pkg.substr(start)
                                                       : full_pkg.substr(start, next - start);
        if (!part.empty()) {
          sub_path += "/" + part;
        }
        if (next == std::string::npos)
          break;
        start = next + 1;
      }
    }
  }

  // Ensure directories exist (base_dir + sub_path)
  std::string dir_path = base_dir + sub_path;
  if (!dir_path.empty()) {
    // Create directories step by step, following the pattern used by other generators
    std::string current_dir = base_dir;
    MKDIR(current_dir.c_str());
    
    // Split sub_path by '/' and create each directory component
    if (!sub_path.empty()) {
      // Remove leading '/' if present
      std::string path_to_split = (sub_path[0] == '/') ? sub_path.substr(1) : sub_path;
      
      // Split by '/' and create each directory
      std::stringstream ss(path_to_split);
      std::string component;
      while (std::getline(ss, component, '/')) {
        if (!component.empty()) {
          current_dir += "/" + component;
          MKDIR(current_dir.c_str());
        }
      }
    }
  }

  filename = dir_path + "/" + snake_case_name + file_suffix + ".cj";

  file_stream.open(filename.c_str());

  // Add a 'cjlint-ignore' comment to thrift_constants.cj file
  if (snake_case_name == "thrift_constants") {
    std::string basename = filename;
    size_t slash = basename.find_last_of('/');
    if (slash != std::string::npos) {
      basename = basename.substr(slash + 1);
    }
    file_stream << "//cjlint-ignore !G.NAM.02 // Filename '" << basename
                << "' does not match the unique externally visible top-level element identifier\n";
  }

  // Add a 'cjlint-ignore' comment if the class name ends with 'Test' but the file name does not
  if (is_test_file) {
    // Check the logical class name ends with 'Test'
    bool class_ends_with_test = false;
    if (construct_name.size() >= 4) {
      class_ends_with_test = construct_name.compare(construct_name.size() - 4, 4, "Test") == 0;
    }

    if (class_ends_with_test) {
      // Extract basename for message
      std::string basename = filename;
      size_t slash = basename.find_last_of('/');
      if (slash != std::string::npos) {
        basename = basename.substr(slash + 1);
      }
      file_stream << "//cjlint-ignore !G.NAM.02 // Filename '" << basename
                  << "' does not match the unique externally visible top-level element identifier '"
                  << construct_name << "'\n";
    }
  }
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
    "    generateCjpmTomlFile: Generate cjpm.toml and 'src' directory (default: false).\n"
    "      Output layout: <out>/gen-cangjie/cjpm.toml and <out>/gen-cangjie/src/*.cj\n"
    // Note: 'depPath' is a temporary workaround and will be removed once the issue is fixed.
    // Currently, cjpm's [dependencies] cannot reference Git repositories - only filesystem paths
    // work. See: https://gitcode.com/Cangjie-TPC/thrift4cj/issues/50
    "    depPath=<path>: REQUIRED. Path to thrift4cj for cjpm.toml [dependencies].\n"
    "    reuseAnyNamespace: If no 'namespace cangjie' or 'namespace *' is set, reuse another "
    "declared namespace (java/kotlin/cpp/swift/...).\n")
