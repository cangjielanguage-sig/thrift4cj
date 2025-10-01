#include "thrift/generate/cangjie/inja.hpp"
#include "thrift/generate/cangjie/t_cangjie_generator.h"
#include <unordered_set>

void t_cangjie_generator::generate_struct(t_struct* tstruct) {
  if (tstruct->is_union()) {
    generate_union(tstruct);
  } else {
    generate_struct_or_exception(tstruct, false);
  }
}

void t_cangjie_generator::generate_xception(t_struct* txception) {
  generate_struct_or_exception(txception, true);
}

void t_cangjie_generator::generate_struct_or_exception(t_struct* tstruct, bool is_exception) {
  ofstream_with_content_based_conditional_update out;
  string entity_type = is_exception ? "exception" : "struct";
  create_new_source_file(out, get_safe_type_identifier(tstruct->get_name()), entity_type);

  // Prepare data for template
  inja::json template_data;
  template_data["package_name"] = get_package_name();
  template_data["struct_name"] = get_safe_type_identifier(tstruct->get_name());
  template_data["is_exception"] = is_exception;

  // Prepare documentation
  if (tstruct->has_doc()) {
    template_data["documentation"] = parse_doc_lines(tstruct->get_doc());
  }

  // Prepare fields data
  auto members = tstruct->get_members();
  auto fields_array = inja::json::array();
  bool has_default_constructor = false;
  bool has_self_recursive_field = false;
  bool has_exception_message_field = false;
  bool has_non_message_fields = false;

  // Detect a mutual recursion that would make default
  // constructors recursively call each other: A has required field B and B has
  // required field A. Optional links are safe (initialized to None).
  auto has_required_direct_ref = [&](t_struct* from, t_struct* to) -> bool {
    const auto& fs = from->get_members();
    for (auto it = fs.begin(); it != fs.end(); ++it) {
      t_field* f = *it;
      if (f->get_req() == t_field::T_OPTIONAL)
        continue; // optional edges are safe for default ctor
      t_type* ft = get_true_type(f->get_type());
      if (ft->is_struct() || ft->is_xception()) {
        if ((t_struct*)ft == to) {
          return true;
        }
      }
    }
    return false;
  };

  std::unordered_set<std::string> accessor_suffix_seen;
  for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
    auto field = *member_iter;
    inja::json field_data;

    // Basic field info
    auto field_name = get_safe_member_name(field->get_name());
    field_data["name"] = field_name;
    field_data["name_raw"] = field->get_name();
    // Build accessor suffix for get/set from the field name.
    // If another field already produced the same suffix (e.g. "this" and "This" -> "This"),
    // append "_<field_id>" to make the accessor method name unique.
    std::string sfx = get_field_accessor_suffix(field->get_name()); // base suffix from field name
    std::string name_title = sfx; // final suffix used in get/set method names
    if (accessor_suffix_seen.find(sfx) != accessor_suffix_seen.end()) { // suffix already seen
      name_title = sfx + std::string("_")
                   + std::to_string(field->get_key()); // append _<id> to make unique
    } else {
      accessor_suffix_seen.insert(sfx); // mark suffix as seen
    }
    field_data["name_title"] = name_title;
    field_data["id"] = field->get_key();

    // Type information
    bool is_optional
        = field->get_req() == t_field::T_OPTIONAL || (field->get_req() != t_field::T_REQUIRED);
    bool is_required = field->get_req() == t_field::T_REQUIRED;

    field_data["type"] = get_type_name(field->get_type(), is_optional);
    field_data["base_type"] = get_type_name(field->get_type(), false);
    field_data["is_optional"] = is_optional;
    field_data["is_required"] = is_required;
    field_data["ttype"] = get_type_enum_value(field->get_type());

    // Documentation
    if (field->has_doc()) {
      field_data["documentation"] = parse_doc_lines(field->get_doc());
    }

    // Default value handling
    if (field->get_value() != nullptr) {
      field_data["has_default"] = true;
      field_data["default_value"] = get_const_value(field->get_type(), field->get_value());
      has_default_constructor = true;
    } else {
      field_data["has_default"] = false;
    }

    // Type-specific information
    auto field_type = get_true_type(field->get_type());
    // Precompute base-type helpers for template
    bool is_bool_base = false;
    bool is_i8_base = false;
    bool is_numeric_base = false;
    bool is_uuid_base = false;
    bool is_data_base = false;
    bool is_double_base = false;
    if (field_type->is_base_type()) {
      auto base = ((t_base_type*)field_type)->get_base();
      is_bool_base = (base == t_base_type::TYPE_BOOL);
      is_i8_base = (base == t_base_type::TYPE_I8);
      is_uuid_base = (base == t_base_type::TYPE_UUID);
      is_double_base = (base == t_base_type::TYPE_DOUBLE);
      is_data_base = (base == t_base_type::TYPE_STRING) && ((t_base_type*)field_type)->is_binary();
      if (base == t_base_type::TYPE_I8 || base == t_base_type::TYPE_I16
          || base == t_base_type::TYPE_I32 || base == t_base_type::TYPE_I64
          || base == t_base_type::TYPE_DOUBLE) {
        is_numeric_base = true;
      }
    }
    field_data["is_bool_base"] = is_bool_base;
    field_data["is_i8_base"] = is_i8_base;
    field_data["is_numeric_base"] = is_numeric_base;
    field_data["is_uuid_base"] = is_uuid_base;
    field_data["is_data_base"] = is_data_base;
    field_data["is_double_base"] = is_double_base;
    if (field_type->is_enum()) {
      field_data["is_enum"] = true;
      field_data["enum_type"] = get_safe_type_identifier(field_type->get_name());
    } else {
      field_data["is_enum"] = false;
    }

    if (field_type->is_container()) {
      field_data["is_container"] = true;
      field_data["container_type"] = get_type_name(field->get_type(), false);
      field_data["is_struct"] = false;
    } else {
      field_data["is_container"] = false;
      // Distinguish user-defined struct/exception vs base types
      if (field_type->is_struct() || field_type->is_xception()) {
        field_data["is_struct"] = true;
        field_data["struct_type"] = get_type_name(field->get_type(), false);
        // Detect recursion patterns unsafe for default constructors:
        // - direct self recursion (field type == this struct)
        // - simple mutual recursion: this -> other (required) and other -> this (required)
        if (is_required) {
          if (field_type == tstruct || has_required_direct_ref((t_struct*)field_type, tstruct)) {
            has_self_recursive_field = true;
          }
        }
      } else {
        field_data["is_struct"] = false;
        field_data["read_method"] = get_struct_read_method_name(field->get_type());
        field_data["write_method"] = get_struct_write_method_name(field->get_type());
        // Mark bools for specialized compare
        if (field_type->is_base_type()) {
          auto base = ((t_base_type*)field_type)->get_base();
          field_data["is_bool_base"] = base == t_base_type::TYPE_BOOL;
        } else {
          field_data["is_bool_base"] = false;
        }
      }
    }

    // Special-case: Exception "message" field
    // If we're generating an exception and there is a non-optional string field named "message",
    // do not redeclare it; use the base Exception.message instead.
    bool is_string_base = field_type->is_base_type()
                          && ((t_base_type*)field_type)->get_base() == t_base_type::TYPE_STRING;
    bool is_exception_message_field
        = is_exception && !is_optional && is_string_base && (field_name == "message");
    field_data["is_exception_message_field"] = is_exception_message_field;
    if (is_exception_message_field) {
      has_exception_message_field = true;
    } else {
      has_non_message_fields = true;
    }

    // Default initialization value
    if (is_optional) {
      field_data["default_init"] = "None";
    } else if (field->get_value() != nullptr) {
      field_data["default_init"] = get_const_value(field->get_type(), field->get_value());
    } else {
      field_data["default_init"] = get_default_value_for_type(field->get_type());
    }

    fields_array.push_back(field_data);
  }

  template_data["fields"] = fields_array;
  template_data["has_default_constructor"] = has_default_constructor;
  template_data["emit_default_ctor"] = !has_self_recursive_field;
  template_data["has_fields"] = !members.empty();
  template_data["exception_has_message_field"] = has_exception_message_field;
  template_data["has_non_message_fields"] = has_non_message_fields;

  out << render_inja_template("struct_or_exception_template.cj.inja", template_data);
  out.close();
}

vector<string> t_cangjie_generator::parse_doc_lines(const string& doc) {
  vector<string> lines;
  string clean_doc = doc;

  // Remove trailing newlines
  while (!clean_doc.empty() && (clean_doc.back() == '\n' || clean_doc.back() == '\r')) {
    clean_doc.pop_back();
  }

  if (clean_doc.empty()) {
    return lines;
  }

  // Split into lines
  stringstream ss(clean_doc);
  string line;
  while (getline(ss, line)) {
    lines.push_back(line);
  }

  return lines;
}

string t_cangjie_generator::get_struct_read_method_name(t_type* type) {
  type = get_true_type(type);

  if (type->is_base_type()) {
    t_base_type::t_base tbase = ((t_base_type*)type)->get_base();
    switch (tbase) {
    case t_base_type::TYPE_STRING:
      if (((t_base_type*)type)->is_binary()) {
        return "readBinary";
      } else {
        return "readString";
      }
    case t_base_type::TYPE_BOOL:
      return "readBool";
    case t_base_type::TYPE_I8:
      return "readByte";
    case t_base_type::TYPE_I16:
      return "readInt16";
    case t_base_type::TYPE_I32:
      return "readInt32";
    case t_base_type::TYPE_I64:
      return "readInt64";
    case t_base_type::TYPE_DOUBLE:
      return "readFloat64";
    case t_base_type::TYPE_UUID:
      return "readUuid";
    default:
      throw "Unsupported read type: " + t_base_type::t_base_name(tbase);
    }
  } else if (type->is_enum()) {
    return "enum_read_special"; // Special marker for enum reading
  }

  throw "Unsupported read type: " + type->get_name();
}

string t_cangjie_generator::get_struct_write_method_name(t_type* type) {
  type = get_true_type(type);

  if (type->is_base_type()) {
    t_base_type::t_base tbase = ((t_base_type*)type)->get_base();
    switch (tbase) {
    case t_base_type::TYPE_STRING:
      if (((t_base_type*)type)->is_binary()) {
        return "writeFieldBinary";
      } else {
        return "writeFieldString";
      }
    case t_base_type::TYPE_BOOL:
      return "writeFieldBool";
    case t_base_type::TYPE_I8:
      return "writeFieldByte";
    case t_base_type::TYPE_I16:
      return "writeFieldInt16";
    case t_base_type::TYPE_I32:
      return "writeFieldInt32";
    case t_base_type::TYPE_I64:
      return "writeFieldInt64";
    case t_base_type::TYPE_DOUBLE:
      return "writeFieldFloat64";
    case t_base_type::TYPE_UUID:
      return "writeFieldUuid";
    default:
      throw "Unsupported write type: " + t_base_type::t_base_name(tbase);
    }
  } else if (type->is_enum()) {
    return "writeFieldEnum";
  }

  throw "Unsupported write type: " + type->get_name();
}

string t_cangjie_generator::capitalize_first_letter(const string& str) {
  if (str.empty())
    return str;
  auto result = str;
  result[0] = toupper(result[0]);
  return result;
}

string t_cangjie_generator::get_default_value_for_type(t_type* type) {
  type = get_true_type(type);

  if (type->is_base_type()) {
    t_base_type::t_base tbase = ((t_base_type*)type)->get_base();
    switch (tbase) {
    case t_base_type::TYPE_STRING:
      if (((t_base_type*)type)->is_binary()) {
        return "Data()";
      } else {
        return "\"\"";
      }
    case t_base_type::TYPE_BOOL:
      return "false";
    case t_base_type::TYPE_I8:
    case t_base_type::TYPE_I16:
    case t_base_type::TYPE_I32:
    case t_base_type::TYPE_I64:
      return "0";
    case t_base_type::TYPE_DOUBLE:
      return "0.0";
    case t_base_type::TYPE_UUID:
      return "UUID()";
    default:
      return "/* TODO: default for " + t_base_type::t_base_name(tbase) + " */";
    }
  } else if (type->is_enum()) {
    // For enums, use the first value
    auto tenum = (t_enum*)type;
    const vector<t_enum_value*>& constants = tenum->get_constants();
    if (!constants.empty()) {
      return get_safe_type_identifier(tenum->get_name()) + "."
             + normalize_name(constants[0]->get_name());
    }
    return "/* TODO: default enum value */";
  } else if (type->is_container()) {
    // For containers, create empty instance
    return get_type_name(type, false) + "()";
  } else if (type->is_struct() || type->is_xception()) {
    // For user-defined structs/exceptions, call default constructor
    return get_type_name(type, false) + "()";
  }

  return "/* TODO: default for " + type->get_name() + " */";
}
