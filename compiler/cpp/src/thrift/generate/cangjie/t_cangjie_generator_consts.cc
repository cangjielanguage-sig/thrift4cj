#include "thrift/generate/cangjie/inja.hpp"
#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::generate_consts(vector<t_const*> consts) {
  if (consts.empty()) {
    return;
  }

  ofstream_with_content_based_conditional_update out;
  create_new_source_file(out, get_safe_type_identifier("constants"), "");

  // Prepare data for template
  inja::json template_data;
  template_data["package_name"] = get_package_name();

  // Prepare constants data
  auto constants_array = inja::json::array();
  for (auto c_iter = consts.begin(); c_iter != consts.end(); ++c_iter) {
    inja::json const_data;
    const_data["name"] = capitalize((*c_iter)->get_name());
    const_data["type"] = get_const_type_name((*c_iter)->get_type());
    const_data["value"] = get_const_value((*c_iter)->get_type(), (*c_iter)->get_value());
    constants_array.push_back(const_data);
  }
  template_data["constants"] = constants_array;

  out << render_inja_template("constants_template.cj.inja", template_data);
  out.close();
}

string t_cangjie_generator::get_const_value(t_type* type, t_const_value* value) {
  type = get_true_type(type);

  if (type->is_base_type()) {
    return get_const_value_for_base_type((t_base_type*)type, value);
  } else if (type->is_enum()) {
    return get_const_value_for_enum((t_enum*)type, value);
  } else if (type->is_map()) {
    return get_const_value_for_map_collection((t_map*)type, value);
  } else if (type->is_list()) {
    return get_const_value_for_list_collection((t_list*)type, value);
  } else if (type->is_set()) {
    return get_const_value_for_set_collection((t_set*)type, value);
  } else if (type->is_struct() || type->is_xception()) {
    // Support struct/exception constants by using default constructor + chained setters
    // For example: Thrift_FooBar().setFoo("foo").setBar("bar")
    t_struct* tstruct = (t_struct*)type;
    const auto& val_map = value->get_map();

    // Start with default constructor
    std::string result = get_type_name(type, false) + "()";

    // For quick field lookup by name
    const std::vector<t_field*>& fields = tstruct->get_members();

    for (auto v_iter = val_map.begin(); v_iter != val_map.end(); ++v_iter) {
      // Key should be the field name
      std::string key_name;
      auto key = v_iter->first;
      try {
        key_name = key->get_string();
      } catch (...) {
        // Fallback: try identifier-based keys if present
        try {
          key_name = key->get_identifier_name();
        } catch (...) {
          continue;
        }
      }

      // Find matching field
      t_field* matched_field = nullptr;
      for (auto f_iter = fields.begin(); f_iter != fields.end(); ++f_iter) {
        if ((*f_iter)->get_name() == key_name) {
          matched_field = *f_iter;
          break;
        }
      }
      if (matched_field == nullptr) {
        throw std::string("type error: ") + type->get_name() + " has no field " + key_name;
      }

      // Build setter name using accessor suffix rules
      std::string setter_suffix = get_field_accessor_suffix(matched_field->get_name());

      // Compute field const value (handles base, enum, collections, nested structs)
      std::string field_value = get_const_value(matched_field->get_type(), v_iter->second);

      // If field is optional, wrap value with Some(...)
      bool is_optional = (matched_field->get_req() == t_field::T_OPTIONAL);
      if (is_optional) {
        field_value = std::string("Some(") + field_value + ")";
      }

      result += ".set" + setter_suffix + "(" + field_value + ")";
    }

    return result;
  } else {
    throw "compiler error: no const of type " + type->get_name();
  }
}

string t_cangjie_generator::get_const_value_for_base_type(t_base_type* type, t_const_value* value) {
  t_base_type::t_base tbase = type->get_base();
  string result;

  switch (tbase) {
  case t_base_type::TYPE_STRING:
    if (type->is_binary()) {
      result = std::string("Data(\"") + get_escaped_string(value) + "\")";
    } else {
      result = "\"" + get_escaped_string(value) + "\"";
    }
    break;
  case t_base_type::TYPE_BOOL:
    result = ((value->get_integer() > 0) ? "true" : "false");
    break;
  case t_base_type::TYPE_I8:
  case t_base_type::TYPE_I16:
  case t_base_type::TYPE_I32:
  case t_base_type::TYPE_I64:
    result = get_type_name(type) + "(" + std::to_string(value->get_integer()) + ")";
    break;
  case t_base_type::TYPE_DOUBLE:
    result = get_type_name(type) + "(";
    if (value->get_type() == t_const_value::CV_INTEGER) {
      result += std::to_string(value->get_integer());
    } else {
      result += std::to_string(value->get_double());
    }
    result += ")";
    break;
  case t_base_type::TYPE_UUID:
    result = "UUID(\"" + get_escaped_string(value) + "\")";
    break;
  default:
    throw "compiler error: no const of base type " + t_base_type::t_base_name(tbase);
  }

  return result;
}

string t_cangjie_generator::get_const_value_for_enum(t_enum* type, t_const_value* value) {
  int64_t int_val = value->get_integer();
  t_enum_value* enum_val = type->get_constant_by_value(int_val);

  if (enum_val != nullptr) {
    return get_safe_type_identifier(type->get_name()) + "." + enum_val->get_name();
  } else {
    // Fallback to integer value if enum value not found
    return get_safe_type_identifier(type->get_name()) + ".findByValue(" + std::to_string(int_val)
           + ").getOrThrow()";
  }
}

string t_cangjie_generator::get_const_value_for_map_collection(t_map* type, t_const_value* value) {
  t_type* ktype = type->get_key_type();
  t_type* vtype = type->get_val_type();

  string result = "TMap<" + get_const_type_name(ktype) + ", " + get_const_type_name(vtype) + ">([";

  const map<t_const_value*, t_const_value*, t_const_value::value_compare>& val = value->get_map();
  bool first = true;

  for (auto v_iter = val.begin(); v_iter != val.end(); ++v_iter) {
    if (!first) {
      result += ", ";
    }
    first = false;
    result += "(";
    result += get_const_value(ktype, v_iter->first);
    result += ", ";
    result += get_const_value(vtype, v_iter->second);
    result += ")";
  }

  result += "])";
  return result;
}

string t_cangjie_generator::get_const_value_for_list_collection(t_list* type,
                                                                t_const_value* value) {
  t_type* etype = type->get_elem_type();

  string result = "TList<" + get_const_type_name(etype) + ">([";

  const vector<t_const_value*>& val = value->get_list();
  bool first = true;

  for (auto v_iter = val.begin(); v_iter != val.end(); ++v_iter) {
    if (!first) {
      result += ", ";
    }
    first = false;
    result += get_const_value(etype, *v_iter);
  }

  result += "])";
  return result;
}

string t_cangjie_generator::get_const_value_for_set_collection(t_set* type, t_const_value* value) {
  t_type* etype = type->get_elem_type();

  string result = "TSet<" + get_const_type_name(etype) + ">([";

  const vector<t_const_value*>& val = value->get_list();
  bool first = true;

  for (auto v_iter = val.begin(); v_iter != val.end(); ++v_iter) {
    if (!first) {
      result += ", ";
    }
    first = false;
    result += get_const_value(etype, *v_iter);
  }

  result += "])";
  return result;
}
