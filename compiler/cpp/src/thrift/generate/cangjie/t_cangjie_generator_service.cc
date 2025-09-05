#include "thrift/generate/cangjie/inja.hpp"
#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::generate_service(t_service* tservice) {
  // Generate main service file (interface, client, processor)
  ofstream_with_content_based_conditional_update out_service;
  create_new_source_file(out_service, tservice->get_name(), "service");

  inja::json service_data;
  service_data["package_name"] = get_package_name();
  service_data["service_name"] = normalize_name(tservice->get_name());
  bool has_parent = tservice->get_extends() != nullptr;
  service_data["has_parent"] = has_parent;
  if (has_parent) {
    service_data["parent_service_name"] = normalize_name(tservice->get_extends()->get_name());
  }

  // Methods
  auto functions = tservice->get_functions();
  auto methods = inja::json::array();

  // Compute imports from service signature
  auto imports_vec = get_service_imports(tservice);
  std::set<std::string> import_set(imports_vec.begin(), imports_vec.end());

  auto push_method = [&](t_function* fn) {
    inja::json m;
    std::string raw_name = fn->get_name();
    std::string name = normalize_name(raw_name);
    m["name"] = name;         // for standalone identifier usage (may be backticked)
    m["name_raw"] = raw_name; // for concatenations like send_/recv_/class suffix
    m["name_title"] = get_field_accessor_suffix(raw_name);
    m["class_prefix"] = capitalize_first_letter(raw_name);
    m["is_oneway"] = fn->is_oneway();
    m["thrift_name"] = raw_name;

    // Return type
    t_type* ret = fn->get_returntype();
    t_type* true_ret = get_true_type(ret);
    bool is_void = true_ret->is_base_type()
                   && ((t_base_type*)true_ret)->get_base() == t_base_type::TYPE_VOID;
    m["is_void"] = is_void;
    if (!is_void) {
      m["return_type"] = get_type_name(ret, false);
      m["return_ttype"] = get_type_enum_value(ret);
      bool is_struct_ret = (true_ret->is_struct() || true_ret->is_xception());
      bool is_enum_ret = true_ret->is_enum();
      bool is_container_ret = true_ret->is_container();
      m["return_is_struct"] = is_struct_ret;
      m["return_is_enum"] = is_enum_ret;
      m["return_is_container"] = is_container_ret;
      m["return_enum_type"] = is_enum_ret ? normalize_name(true_ret->get_name()) : "";
      bool return_is_i8 = true_ret->is_base_type()
                          && ((t_base_type*)true_ret)->get_base() == t_base_type::TYPE_I8;
      m["return_is_i8"] = return_is_i8;
      bool return_is_uuid = true_ret->is_base_type()
                            && ((t_base_type*)true_ret)->get_base() == t_base_type::TYPE_UUID;
      m["return_is_uuid"] = return_is_uuid;
      if (!is_struct_ret && !is_enum_ret && !is_container_ret) {
        m["return_read_method"] = get_struct_read_method_name(ret);
        m["return_write_method"] = get_struct_write_method_name(ret);

        auto get_value_write_method_name_local = [&](t_type* t) -> string {
          t = get_true_type(t);
          if (t->is_base_type()) {
            auto b = ((t_base_type*)t)->get_base();
            switch (b) {
            case t_base_type::TYPE_STRING:
              return "writeString";
            case t_base_type::TYPE_BOOL:
              return "writeBool";
            case t_base_type::TYPE_I8:
              return "writeByte";
            case t_base_type::TYPE_I16:
              return "writeInt16";
            case t_base_type::TYPE_I32:
              return "writeInt32";
            case t_base_type::TYPE_I64:
              return "writeInt64";
            case t_base_type::TYPE_DOUBLE:
              return "writeFloat64";
            case t_base_type::TYPE_UUID:
              return "writeUuid";
            default:
              return "";
            }
          } else if (t->is_enum()) {
            return "writeInt32";
          }
          return "";
        };
        m["return_value_write_method"] = get_value_write_method_name_local(ret);
      } else {
        m["return_read_method"] = "";
        m["return_write_method"] = "";
        m["return_value_write_method"] = "";
      }
    }

    // Args
    auto arg_struct = fn->get_arglist();
    auto arg_fields = arg_struct->get_members();
    auto args = inja::json::array();

    auto get_value_write_method_name = [&](t_type* t) -> string {
      t = get_true_type(t);
      if (t->is_base_type()) {
        auto b = ((t_base_type*)t)->get_base();
        switch (b) {
        case t_base_type::TYPE_STRING:
          return "writeString";
        case t_base_type::TYPE_BOOL:
          return "writeBool";
        case t_base_type::TYPE_I8:
          return "writeByte";
        case t_base_type::TYPE_I16:
          return "writeInt16";
        case t_base_type::TYPE_I32:
          return "writeInt32";
        case t_base_type::TYPE_I64:
          return "writeInt64";
        case t_base_type::TYPE_DOUBLE:
          return "writeFloat64";
        case t_base_type::TYPE_UUID:
          return "writeUuid";
        default:
          return "";
        }
      } else if (t->is_enum()) {
        return "writeInt32";
      }
      return "";
    };
    for (auto a_iter = arg_fields.begin(); a_iter != arg_fields.end(); ++a_iter) {
      t_field* fld = *a_iter;
      inja::json a;
      std::string aname = normalize_name(fld->get_name());
      a["name"] = aname;
      a["name_title"] = get_field_accessor_suffix(fld->get_name());
      a["id"] = fld->get_key();
      bool thrift_optional = fld->get_req() == t_field::T_OPTIONAL;
      t_type* ft = get_true_type(fld->get_type());
      bool force_optional_struct = (ft->is_struct() || ft->is_xception());
      bool is_optional = thrift_optional || force_optional_struct;
      a["is_optional"] = is_optional;
      a["ctor_param_type"] = get_type_name(fld->get_type(), thrift_optional);
      a["type"] = get_type_name(fld->get_type(), is_optional);
      a["field_decl_type"] = is_optional ? ("?" + get_type_name(fld->get_type(), false))
                                         : get_type_name(fld->get_type(), false);
      // Default initialization for fields to allow default constructor
      if (is_optional) {
        a["default_init"] = "None";
      } else {
        a["default_init"] = get_default_value_for_type(fld->get_type());
      }

      if (is_optional) {
        if (thrift_optional) {
          a["ctor_init"] = aname; // parameter is Option already
        } else {
          a["ctor_init"] = std::string("Some(") + aname + ")";
        }
      } else {
        a["ctor_init"] = aname;
      }
      a["ttype"] = get_type_enum_value(fld->get_type());

      bool is_i8 = ft->is_base_type() && ((t_base_type*)ft)->get_base() == t_base_type::TYPE_I8;
      a["is_i8_base"] = is_i8;
      bool is_uuid = ft->is_base_type() && ((t_base_type*)ft)->get_base() == t_base_type::TYPE_UUID;
      a["is_uuid_base"] = is_uuid;
      bool is_required_struct = (ft->is_struct() || ft->is_xception()) && !thrift_optional;
      a["is_required_struct"] = is_required_struct;
      if (ft->is_enum()) {
        a["is_enum"] = true;
        a["enum_type"] = normalize_name(ft->get_name());
      } else {
        a["is_enum"] = false;
      }
      if (ft->is_container()) {
        a["is_container"] = true;
        a["container_type"] = get_type_name(fld->get_type(), false);
        a["is_struct"] = false;
      } else {
        a["is_container"] = false;
        if (ft->is_struct() || ft->is_xception()) {
          a["is_struct"] = true;
          a["struct_type"] = get_type_name(fld->get_type(), false);
        } else {
          a["is_struct"] = false;
          a["read_method"] = get_struct_read_method_name(fld->get_type());
          a["value_write_method"] = get_value_write_method_name(fld->get_type());
        }
      }
      args.push_back(a);
    }
    m["args"] = args;

    // Throws
    auto xstruct = fn->get_xceptions();
    auto xfields = xstruct ? xstruct->get_members() : std::vector<t_field*>{};
    auto throws = inja::json::array();
    for (auto x_iter = xfields.begin(); x_iter != xfields.end(); ++x_iter) {
      t_field* xf = *x_iter;
      inja::json xj;
      xj["id"] = xf->get_key();
      xj["name"] = normalize_name(xf->get_name());
      xj["name_raw"] = xf->get_name();
      xj["name_title"] = get_field_accessor_suffix(xf->get_name());
      xj["type"] = get_type_name(xf->get_type(), false);
      throws.push_back(xj);
    }
    m["throws"] = throws;
    m["has_throws"] = !xfields.empty();
    m["has_args"] = !arg_fields.empty();

    // Process result type for processor
    m["process_result_type"] = std::string(m["class_prefix"]) + "Result";

    methods.push_back(m);
  };

  for (auto f_iter = functions.begin(); f_iter != functions.end(); ++f_iter) {
    push_method(*f_iter);
  }

  service_data["methods"] = methods;
  // finalize imports
  vector<string> imports(import_set.begin(), import_set.end());
  service_data["imports"] = imports;

  out_service << render_inja_template("service_template.cj.inja", service_data);
  out_service.close();

  // Generate args/results helper file
  ofstream_with_content_based_conditional_update out_args;
  create_new_source_file(out_args, tservice->get_name() + std::string("ArgsResults"),
                         "service_args");

  inja::json args_results_data = service_data;
  // imports remain same (empty by default)
  out_args << render_inja_template("service_args_results_template.cj.inja", args_results_data);
  out_args.close();
}

vector<string> t_cangjie_generator::get_service_imports(t_service* tservice) {
  bool has_list = false;
  bool has_set = false;
  bool has_map = false;
  bool has_uuid = false;

  vector<string> imports;
  if (auto parent = tservice->get_extends()) {
    auto current_pkg = get_package_name(program_);
    auto parent_pkg = get_package_name(parent->get_program());
    if (parent_pkg != current_pkg) {
      imports.push_back(parent_pkg + std::string(".") + parent->get_name());
    }
  }

  auto functions = tservice->get_functions();
  auto consider_type = [&](t_type* t) {
    t = get_true_type(t);
    if (t->is_list()) {
      has_list = true;
      auto et = get_true_type(((t_list*)t)->get_elem_type());
      if (et->is_base_type() && ((t_base_type*)et)->get_base() == t_base_type::TYPE_UUID)
        has_uuid = true;
    } else if (t->is_set()) {
      has_set = true;
      auto et = get_true_type(((t_set*)t)->get_elem_type());
      if (et->is_base_type() && ((t_base_type*)et)->get_base() == t_base_type::TYPE_UUID)
        has_uuid = true;
    } else if (t->is_map()) {
      has_map = true;
      auto kt = get_true_type(((t_map*)t)->get_key_type());
      auto vt = get_true_type(((t_map*)t)->get_val_type());
      if (kt->is_base_type() && ((t_base_type*)kt)->get_base() == t_base_type::TYPE_UUID)
        has_uuid = true;
      if (vt->is_base_type() && ((t_base_type*)vt)->get_base() == t_base_type::TYPE_UUID)
        has_uuid = true;
    } else if (t->is_base_type()) {
      if (((t_base_type*)t)->get_base() == t_base_type::TYPE_UUID) {
        has_uuid = true;
      }
    }
  };

  for (auto f : functions) {
    consider_type(f->get_returntype());
    auto args = f->get_arglist()->get_members();
    for (auto* fld : args)
      consider_type(fld->get_type());
  }

  if (has_list)
    imports.push_back("thrift4cj.TList");
  if (has_set)
    imports.push_back("thrift4cj.TSet");
  if (has_map)
    imports.push_back("thrift4cj.TMap");
  if (has_uuid)
    imports.push_back("thrift4cj.UUID");

  return imports;
}
