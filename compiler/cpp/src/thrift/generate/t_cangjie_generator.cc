#include "thrift/generate/cangjie/t_cangjie_generator.h"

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

string t_cangjie_generator::normalize_name(string name) {
  return name;
}

void t_cangjie_generator::create_new_source_file(
  ofstream_with_content_based_conditional_update& file_stream,
  string construct_name
) {
  string out_dir = get_out_dir();
  string enum_filename = out_dir + "/src/" + construct_name + ".cj";

  file_stream.open(enum_filename.c_str());

  file_stream << autogen_comment() << "\n";
}

#define CANGJIE_NAME "Cangjie 1.0.0"

std::string t_cangjie_generator::display_name() const {
  return CANGJIE_NAME;
}

THRIFT_REGISTER_GENERATOR(cangjie, CANGJIE_NAME, "    TODO: TBD\n")
