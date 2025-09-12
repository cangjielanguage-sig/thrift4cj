#include "thrift/generate/cangjie/t_cangjie_generator.h"

/**
 * Defines type alises in Cangjie way:
 *
 * type NewSymbolicName = Set<String>
 */
void t_cangjie_generator::generate_typedef(t_typedef* ttypedef) {
  // Prepare data for template
  inja::json template_data;
  template_data["package_name"] = get_package_name();

  template_data["type_name"] = get_type_name(ttypedef, false);
  template_data["symbolic_type_name"] = get_safe_type_identifier(ttypedef->get_symbolic());

  ofstream_with_content_based_conditional_update out;
  create_new_source_file(out, get_safe_type_identifier(ttypedef->get_symbolic()), "typedef");
  out << render_inja_template("typedef_template.cj.inja", template_data);
  out.close();
}
