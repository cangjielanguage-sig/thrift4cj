#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::generate_enum(t_enum* tenum) {
    int ic = indent_count();
    ofstream_with_content_based_conditional_update out;
    create_new_source_file(out, tenum->get_name());
    generate_enum_imports(out, tenum);
    reset_indent();
    generate_enum_declaration(out, tenum);
    out << scope_up();
    generate_enum_values(out, tenum);
    generate_enum_methods(out, tenum);
    out << scope_down();
    out.close();
    indent_validate(ic, "generate_enum");
}

void t_cangjie_generator::generate_enum_imports(ostream& out, t_enum* tenum) {
  generate_package_declaration(out);
  out << "import thrift4cj.TEnum\n";
  out << "import thrift4cj.TProtocol\n";
  out << "import thrift4cj.TProtocolException\n\n";
}

void t_cangjie_generator::generate_enum_declaration(ostream& out, t_enum* tenum) {
    string enum_name = get_type_name(tenum, false);
    out << indent() << "public enum " << enum_name << " <: TEnum<" << enum_name << "> & Equatable<" << enum_name << ">";
}

void t_cangjie_generator::generate_enum_values(ostream& out, t_enum* tenum) {
    vector<t_enum_value*> constants = tenum->get_constants();
    vector<t_enum_value*>::iterator c_iter;

    for (c_iter = constants.begin(); c_iter != constants.end(); ++c_iter) {
        out << indent() << "| " << normalize_name((*c_iter)->get_name()) << '\n';
    }
    out << '\n';
}

void t_cangjie_generator::generate_enum_methods(ostream& out, t_enum* tenum) {
    string enum_name = get_type_name(tenum, false);
    vector<t_enum_value*> constants = tenum->get_constants();
    
    // Generate operator ==
    out << indent() << "public operator func ==(other: " << enum_name << "): Bool" << scope_up();
    out << indent() << "match ((this, other))" << scope_up();
    
    for (auto c_iter = constants.begin(); c_iter != constants.end(); ++c_iter) {
        string value_name = normalize_name((*c_iter)->get_name());
        out << indent() << "case (" << value_name << ", " << value_name << ") => true\n";
    }
    out << indent() << "case _ => false\n";
    out << scope_down();
    out << scope_down();
    out << '\n';
    
    // Generate rawValue property
    out << indent() << "public prop rawValue: Int32" << scope_up();
    out << indent() << "get()" << scope_up();
    out << indent() << "return match (this)" << scope_up();
    
    for (auto c_iter = constants.begin(); c_iter != constants.end(); ++c_iter) {
        string value_name = normalize_name((*c_iter)->get_name());
        int value = (*c_iter)->get_value();
        out << indent() << "case " << value_name << " => " << value << '\n';
    }
    
    out << scope_down();
    out << scope_down();
    out << scope_down();
    out << '\n';
    
    // Generate fromInt32 method
    out << indent() << "public static func fromInt32(value: Int32): " << enum_name << scope_up();
    out << indent() << "match (value)" << scope_up();
    
    for (auto c_iter = constants.begin(); c_iter != constants.end(); ++c_iter) {
        string value_name = normalize_name((*c_iter)->get_name());
        int value = (*c_iter)->get_value();
        out << indent() << "case " << value << " => " << value_name << '\n';
    }
    
    out << indent() << "case _ => throw TProtocolException(\"Value '${value}' is not supported for the enum " << enum_name << "\")\n";
    out << scope_down();
    out << scope_down();
    out << '\n';
    
    // Generate read method
    out << indent() << "public static func read(protocol: TProtocol): TEnum<" << enum_name << ">" << scope_up();
    out << indent() << "let rawValue = protocol.readInt32()\n";
    out << indent() << "return fromInt32(rawValue)\n";
    out << scope_down();
    out << '\n';
    
    // Generate write method
    out << indent() << "public func write(protocol: TProtocol): Unit" << scope_up();
    out << indent() << "protocol.writeInt32(this.rawValue)\n";
    out << scope_down();
    out << '\n';
}
