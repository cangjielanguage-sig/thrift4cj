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

#define CANGJIE_NAME "Cangjie 1.0.0"

std::string t_cangjie_generator::display_name() const {
  return CANGJIE_NAME;
}

THRIFT_REGISTER_GENERATOR(cangjie, CANGJIE_NAME, "    TODO: TBD\n")
