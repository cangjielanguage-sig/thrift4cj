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
    auto module_src_path = module_path + "/src";
    MKDIR(module_src_path.c_str());
    generate_cjpm_toml_file(module_path);
    // generate_interface_file(module_src_path);
    // generate_implementation_file(module_src_path);
  }
}

void t_cangjie_generator::close_generator() {
  // stick our constants declarations at the end of the header file
  // since they refer to things we are defining.
  f_decl_ << constants_declarations_ << '\n';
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
  std::string tomlContent = R"(
[package]
  name = "thrift_package_name_placeholder"
  output-type = "dynamic"
  version = "1.0.0"
  cjc-version = "1.0.0"
  compile-option = "-O1 -Woff all --diagnostic-format=noColor"
  override-compile-option = ""
  src-dir = "src"
  target-dir = "target"
  link-option = ""
  [package.package-configuration]

# TODO: fix this with URL to git repository when the Cangjie dependency issue is resolved
[dependencies]
  thrift4cj = { path="../../../../../lib/cangjie" }

[target]
  [target.aarch64-unknown-linux]
    [target.aarch64-unknown-linux.bin-dependencies]
      path-option = ["${CANGJIE_STDX_PATH}/linux_aarch64_llvm/dynamic/stdx"]
  [target.x86_64-unknown-linux-gnu]
    [target.x86_64-unknown-linux-gnu.bin-dependencies]
      path-option = ["${CANGJIE_STDX_PATH}/linux_x86_64_llvm/dynamic/stdx"]
  [target.aarch64-apple-darwin]
    [target.aarch64-apple-darwin.bin-dependencies]
      path-option = ["${CANGJIE_STDX_PATH}/darwin_aarch64_llvm/dynamic/stdx"]
  [target.x86_64-w64-mingw32]
    [target.x86_64-w64-mingw32.bin-dependencies]
      path-option = ["${CANGJIE_STDX_PATH}\\windows_x86_64_llvm\\dynamic\\stdx"]  
  )";
  // Replace placeholder to the actual package name
  const std::string placeholder = "thrift_package_name_placeholder";
  size_t pos = tomlContent.find(placeholder);
  if (pos != std::string::npos) {
    tomlContent.replace(pos, placeholder.length(), get_package_name(program_));
  }
  return tomlContent;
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
