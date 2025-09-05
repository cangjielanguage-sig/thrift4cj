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

  std::set<string> imports;
  get_typedef_imports(ttypedef, imports);
  template_data["imports"] = imports;
  template_data["needs_imports"] = !imports.empty();

  template_data["type_name"] = get_type_name(ttypedef, false);
  template_data["symbolic_type_name"] = normalize_name(ttypedef->get_symbolic());

  ofstream_with_content_based_conditional_update out;
  create_new_source_file(out, ttypedef->get_symbolic(), "typedef");
  out << render_inja_template("typedef_template.cj.inja", template_data);
  out.close();
}

void t_cangjie_generator::get_typedef_imports(t_type* ttype, set<string>& imports) {
  auto has_enum = false;
  auto has_list = false;
  auto has_map = false;
  auto has_set = false;
  auto has_uuid = false;

  t_type* field_type = ttype->get_true_type();
  if (field_type->is_enum()) {
    has_enum = true;
  } else if (field_type->is_list()) {
    has_list = true;
    t_list* tlist = (t_list*)field_type;
    get_typedef_imports(tlist->get_elem_type(), imports);
  } else if (field_type->is_map()) {
    has_map = true;
    t_map* tmap = (t_map*)field_type;
    get_typedef_imports(tmap->get_key_type(), imports);
    get_typedef_imports(tmap->get_val_type(), imports);
  } else if (field_type->is_set()) {
    has_set = true;
    t_set* tset = (t_set*)field_type;
    get_typedef_imports(tset->get_elem_type(), imports);
  } else if (field_type->is_base_type()) {
    t_base_type* base_type = (t_base_type*)field_type;
    if (base_type->get_base() == t_base_type::TYPE_UUID) {
      has_uuid = true;
    }
  }

  if (has_enum) {
    imports.insert("thrift4cj.TEnum");
  }
  if (has_list) {
    imports.insert("thrift4cj.TList");
  }
  if (has_map) {
    imports.insert("thrift4cj.TMap");
  }
  if (has_set) {
    imports.insert("thrift4cj.TSet");
  }
  if (has_uuid) {
    imports.insert("thrift4cj.UUID");
  }
}
