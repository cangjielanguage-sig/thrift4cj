#include "thrift/generate/cangjie/inja.hpp"
#include "thrift/generate/cangjie/t_cangjie_generator.h"
#include <unordered_set>

void t_cangjie_generator::generate_union(t_struct* tunion) {
  ofstream_with_content_based_conditional_update out;
  create_new_source_file(out, get_safe_type_identifier(tunion->get_name()), "union");

  // Prepare data for template
  inja::json template_data;
  template_data["package_name"] = get_package_name();
  template_data["union_name"] = get_safe_type_identifier(tunion->get_name());

  // Prepare documentation
  if (tunion->has_doc()) {
    template_data["documentation"] = parse_doc_lines(tunion->get_doc());
  } else {
    template_data["documentation"] = inja::json::array();
  }

  // Prepare fields data
  auto members = tunion->get_members();
  auto fields_array = inja::json::array();

  std::unordered_set<std::string> accessor_suffix_seen;
  for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
    auto member = *member_iter;
    inja::json field_data;

    field_data["id"] = member->get_key();
    field_data["name"] = get_safe_member_name(member->get_name());
    field_data["name_raw"] = member->get_name();
    field_data["accessor_name"] = get_field_accessor_suffix(member->get_name());
    field_data["type_name"] = get_type_name(member->get_type(), false);
    field_data["ttype"] = get_type_enum_value(member->get_type());

    // Analyze field type for different handling
    t_type* field_type = get_true_type(member->get_type());

    field_data["is_primitive"] = field_type->is_base_type();
    field_data["is_enum"] = field_type->is_enum();
    field_data["is_container"] = field_type->is_container();
    field_data["is_struct"] = field_type->is_struct() || field_type->is_xception();
    field_data["is_data_base"] = false;
    field_data["is_double_base"] = false;

    if (field_type->is_base_type()) {
      auto tbase = ((t_base_type*)field_type)->get_base();
      field_data["is_i8_base"] = (tbase == t_base_type::TYPE_I8);
      bool is_double_base = (tbase == t_base_type::TYPE_DOUBLE);
      field_data["is_double_base"] = is_double_base;
      bool is_data_base
          = (tbase == t_base_type::TYPE_STRING) && ((t_base_type*)field_type)->is_binary();
      field_data["is_data_base"] = is_data_base;

      // Set read and write methods for primitive types
      switch (tbase) {
      case t_base_type::TYPE_STRING:
        if (((t_base_type*)field_type)->is_binary()) {
          field_data["read_method"] = "readBinary";
          field_data["write_method"] = "writeBinary";
        } else {
          field_data["read_method"] = "readString";
          field_data["write_method"] = "writeString";
        }
        break;
      case t_base_type::TYPE_BOOL:
        field_data["read_method"] = "readBool";
        field_data["write_method"] = "writeBool";
        break;
      case t_base_type::TYPE_I8:
        field_data["read_method"] = "readInt8";
        field_data["write_method"] = "writeInt8";
        break;
      case t_base_type::TYPE_I16:
        field_data["read_method"] = "readInt16";
        field_data["write_method"] = "writeInt16";
        break;
      case t_base_type::TYPE_I32:
        field_data["read_method"] = "readInt32";
        field_data["write_method"] = "writeInt32";
        break;
      case t_base_type::TYPE_I64:
        field_data["read_method"] = "readInt64";
        field_data["write_method"] = "writeInt64";
        break;
      case t_base_type::TYPE_DOUBLE:
        field_data["read_method"] = "readFloat64";
        field_data["write_method"] = "writeFloat64";
        break;
      case t_base_type::TYPE_UUID:
        field_data["read_method"] = "readUuid";
        field_data["write_method"] = "writeUuid";
        break;
      default:
        field_data["read_method"] = "readString";
        field_data["write_method"] = "writeString";
      }
    } else if (field_type->is_enum()) {
      field_data["enum_type"] = get_type_name(field_type, false);
    } else if (field_type->is_container()) {
      field_data["container_type"] = get_type_name(field_type, false);
    } else if (field_type->is_struct() || field_type->is_xception()) {
      field_data["struct_type"] = get_type_name(field_type, false);
    }

    fields_array.push_back(field_data);
  }
  template_data["fields"] = fields_array;

  out << render_inja_template("union_template.cj.inja", template_data);
  out.close();
}
