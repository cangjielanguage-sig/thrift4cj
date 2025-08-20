#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::generate_enum(t_enum* tenum) {
  int ic = indent_count();
  string out_dir = get_out_dir();
  string enum_filename = out_dir + "/" + tenum->get_name() + ".cj";

  ofstream_with_content_based_conditional_update file_stream;
  file_stream.open(enum_filename.c_str());

  file_stream << autogen_comment() << "\n";
  generate_enum(file_stream, tenum);

  file_stream.close();
}

void t_cangjie_generator::generate_enum(ostream& out, t_enum* tenum) {
  reset_indent();
  out << indent() << "public enum " << get_type_name(tenum, false) << scope_up();

  vector<t_enum_value*> constants = tenum->get_constants();
  vector<t_enum_value*>::iterator c_iter;

  for (c_iter = constants.begin(); c_iter != constants.end(); ++c_iter) {
    int value = (*c_iter)->get_value();
    out << indent() << "| " << normalize_name((*c_iter)->get_name()) << " = " << value << '\n';
  }

  out << scope_down();
}
