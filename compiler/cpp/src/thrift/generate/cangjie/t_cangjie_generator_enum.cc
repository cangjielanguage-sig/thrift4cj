#include "thrift/generate/cangjie/inja.hpp"
#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::generate_enum(t_enum* tenum) {
  ofstream_with_content_based_conditional_update out;
  create_new_source_file(out, get_safe_type_identifier(tenum->get_name()), "enum");

  // Prepare data for template
  inja::json template_data;
  template_data["package_name"] = get_package_name();
  template_data["enum_name"] = get_safe_type_identifier(tenum->get_name());

  // Prepare enum values
  auto constants = tenum->get_constants();
  auto enum_values = inja::json::array();
  for (auto c_iter = constants.begin(); c_iter != constants.end(); ++c_iter) {
    inja::json value_data;
    value_data["name"] = normalize_name((*c_iter)->get_name());
    value_data["value"] = (*c_iter)->get_value();
    enum_values.push_back(value_data);
  }
  template_data["enum_values"] = enum_values;

  out << render_inja_template("enum_template.cj.inja", template_data);
  out.close();
}
