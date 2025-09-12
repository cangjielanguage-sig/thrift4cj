#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::init_generator() {
  // Make output directory
  string module = get_module_name(program_);
  string out_dir = get_out_dir();
  string module_path = out_dir;
  string name = program_name_;
  MKDIR(module_path.c_str());

  indent_count();

  // Only create src directory and cjpm.toml if the option is enabled
  if (generateCjpmTomlFile_) {
    // Conventional layout under get_out_dir(): cjpm.toml at module root, sources in 'src'
    auto module_src_path = module_path + "/src";
    MKDIR(module_src_path.c_str());
    generate_cjpm_toml_file(module_path);
  }
}

void t_cangjie_generator::close_generator() {
  if (!generateCjpmTomlFile_)
    return;

  // Always emit a minimal package.cj with the root package name at src root
  // (covers the case when namespace encodes the package name, like gen_test.structs)
  std::string root = get_package_name(program_);
  size_t dot = root.find('.');
  if (dot != std::string::npos) {
    root = root.substr(0, dot);
  }
  std::string package_file = get_out_dir() + "/src/package.cj";
  ofstream_with_content_based_conditional_update os;
  os.open(package_file);
  os << "package " << root << "\n";
  os.close();
}

std::string t_cangjie_generator::get_module_name(const t_program* program) {
  std::string real_module = program->get_namespace("cangjie");
  if (real_module.empty()) {
    return program->get_name();
  }
  return real_module;
}

std::string t_cangjie_generator::get_package_name(const t_program* program) {
  std::string cangjie_namespace = program->get_namespace("cangjie");
  if (!cangjie_namespace.empty()) {
    return lowercase(cangjie_namespace);
  }

  // If enabled, reuse any other declared namespace
  if (reuseAnyNamespace_) {
    const auto& all_ns = program->get_namespaces();
    if (!all_ns.empty()) {
      static const char* preferred[]
          = {"java", "kotlin", "swift", "cpp", "go", "py", "cl", "c_glib"};
      for (const char* lang : preferred) {
        auto it = all_ns.find(lang);
        if (it != all_ns.end() && !it->second.empty()) {
          return lowercase(it->second);
        }
      }
      // Fallback to the first available namespace value
      return lowercase(all_ns.begin()->second);
    }
  }

  // Final fallback: program name
  return lowercase(program->get_name());
}

string t_cangjie_generator::get_package_declaration() {
  ostringstream includes;
  includes << "package " << get_package_name(program_) << "\n\n";
  return includes.str();
}

void t_cangjie_generator::generate_cjpm_toml_file(const string& module_src_path) {
  auto f_toml_fullname = module_src_path + "/" + "cjpm.toml";
  f_toml_.open(f_toml_fullname.c_str());
  f_toml_ << get_toml_file_content();
}

std::string t_cangjie_generator::get_toml_file_content() {
  // Use only the root (before first '.') from cangjie namespace for package name in cjpm.toml
  std::string pkg = get_package_name(program_);
  size_t dot_pos = pkg.find('.');
  if (dot_pos != std::string::npos) {
    pkg = pkg.substr(0, dot_pos);
  }
  if (depPath_.empty()) {
    throw std::string("cangjie:depPath must be specified when generateCjpmTomlFile is enabled");
  }

  inja::json data;
  data["package_root_name"] = pkg;
  data["src_dir"] = "src";
  data["dep_path"] = depPath_;
  return render_inja_template("cjpm_toml_template.inja", data);
}

void t_cangjie_generator::generate_interface_file(const string& module_src_path) {
  string f_decl_name = program_name_ + ".cj";
  string f_decl_fullname = module_src_path + "/" + f_decl_name;
  f_decl_.open(f_decl_fullname.c_str());

  f_decl_ << autogen_comment() << '\n';

  f_decl_ << get_package_declaration() << '\n';
  // f_decl_ << cangjie_imports() << cangjie_thrift_imports() << '\n';
}

void t_cangjie_generator::generate_implementation_file(const string& module_src_path) {
  string f_impl_name = program_name_ + "_impl.cj";
  string f_impl_fullname = module_src_path + "/" + f_impl_name;
  f_impl_.open(f_impl_fullname.c_str());

  f_impl_ << autogen_comment() << '\n';

  f_impl_ << get_package_declaration() << '\n';
  // f_impl_ << cangjie_imports() << cangjie_thrift_imports() << '\n';
}
