#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::generate_struct(t_struct* tstruct) {
    int ic = indent_count();
    ofstream_with_content_based_conditional_update out;
    create_new_source_file(out, tstruct->get_name());
    generate_struct_imports(out, tstruct);
    reset_indent();
    generate_struct_declaration(out, tstruct);
		out << scope_up();
    generate_struct_fields(out, tstruct);
    generate_struct_constructor(out, tstruct);
    generate_struct_equals_operator(out, tstruct);
    generate_struct_hashcode_method(out, tstruct);
    generate_struct_read_method(out, tstruct);
    generate_struct_write_method(out, tstruct);
    out << scope_down();
    out.close();
    indent_validate(ic, "generate_struct");
}

void t_cangjie_generator::generate_package_declaration(ostream& out) {
  out << get_package_declaration();
}

void t_cangjie_generator::generate_struct_imports(ostream& out, t_struct* tstruct) {
  generate_package_declaration(out);
  out << "import thrift4cj.TType\n";
  out << "import thrift4cj.TField\n";
  out << "import thrift4cj.TProtocol\n";
  out << "import thrift4cj.TProtocolException\n\n";
}

void t_cangjie_generator::generate_struct_declaration(ostream& out, t_struct* tstruct) {
    out << indent() << "public class " << get_type_name(tstruct, false) 
        << " <: Equatable<" << get_type_name(tstruct, false) << "> & Hashable";
}

void t_cangjie_generator::generate_struct_fields(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        bool is_optional = field->get_req() == t_field::T_OPTIONAL;
        string field_type = get_type_name(field->get_type(), is_optional);
        out << indent() << "public var " << normalize_name(field->get_name()) 
            << ": " << field_type << '\n';
    }
    out << '\n';
}

void t_cangjie_generator::generate_struct_constructor(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public init(";
    
    bool first = true;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        if (!first) out << ", ";
        first = false;
        
        t_field* field = *member_iter;
        bool is_optional = field->get_req() == t_field::T_OPTIONAL;
        string field_type = get_type_name(field->get_type(), is_optional);
        out << normalize_name(field->get_name()) << ": " << field_type;
    }
    
    out << ")" << scope_up();
    
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        out << indent() << "this." << field_name << " = " << field_name << '\n';
    }
    
    out << scope_down();
    out << '\n';
}

void t_cangjie_generator::generate_struct_equals_operator(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public operator func ==(other: " << get_type_name(tstruct, false) << "): Bool" << scope_up();
    out << indent() << "return ";
    
    bool first = true;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        if (!first) out << " &&\n" << indent() << "            ";
        first = false;
        
        t_field* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        out << "this." << field_name << " == other." << field_name;
    }
    
    out << '\n';
    out << scope_down();
    out << '\n';
}

void t_cangjie_generator::generate_struct_hashcode_method(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public func hashCode(): Int64" << scope_up();
    out << indent() << "var hasher = DefaultHasher()\n";
    out << indent() << "var hash: Int64 =\n";
    
    bool first = true;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        if (!first) out << " ^\n";
        first = false;
        
        t_field* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        out << indent() << "            this." << field_name << ".hashCode()";
    }
    
    out << '\n';
    out << indent() << "hasher.write(hash)\n";
    out << indent() << "return hasher.finish()\n";
    out << scope_down();
    out << '\n';
}

void t_cangjie_generator::generate_struct_read_method(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public static func read(protocol: TProtocol): " << get_type_name(tstruct, false) << scope_up();
    
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        string field_type = get_type_name(field->get_type(), true);
        out << indent() << "var " << normalize_name(field->get_name()) << ": " << field_type << " = None\n";
    }
    out << '\n';
    
    out << indent() << "protocol.readStructBegin()\n";
    out << indent() << "while (true)" << scope_up();
    out << indent() << "let field = protocol.readFieldBegin()\n";
    out << indent() << "match ((field.id, field.fieldType))" << scope_up();
    out << indent() << "case (_, TType.STOP) => break\n";
    
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        string ttype = type_to_enum(field->get_type());
        string read_method = get_struct_read_method_name(field->get_type());
        
        out << indent() << "case (" << field->get_key() << ", " << ttype << ") => "
            << field_name << " = protocol." << read_method << "()\n";
    }
    
    out << indent() << "case (_, _) => () //protocol.skip(unknownType)\n";
    out << scope_down();
    out << indent() << "protocol.readFieldEnd()\n";
    out << scope_down();
    out << indent() << "protocol.readStructEnd()\n";
    out << '\n';
    
    // Validate required fields
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        if (field->get_req() == t_field::T_REQUIRED) {
            string field_name = normalize_name(field->get_name());
            out << indent() << "// Validate required fields\n";
            out << indent() << "if (" << field_name << ".isNone())" << scope_up();
            out << indent() << "throw TProtocolException(\"Required field '" << field_name << "' is missing\")\n";
            out << scope_down();
        }
    }
    
    out << '\n';
    out << indent() << "return " << get_type_name(tstruct, false) << "(\n";
    
    bool first = true;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        if (!first) out << ",\n";
        first = false;
        
        t_field* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        
        out << indent() << "            ";
        if (field->get_req() == t_field::T_REQUIRED) {
            out << field_name << ".getOrThrow()";
        } else {
            out << field_name;
        }
    }
    
    out << '\n' << indent() << "        )\n";
    out << scope_down();
    out << '\n';
}

void t_cangjie_generator::generate_struct_write_method(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public func write(protocol: TProtocol): Unit" << scope_up();
    out << indent() << "protocol.writeStructBegin(\"" << tstruct->get_name() << "\")\n";
    
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        string write_method = get_struct_write_method_name(field->get_type());
        
        out << indent() << "protocol." << write_method << "(" << field->get_key() 
            << ", \"" << field_name << "\", this." << field_name << ")\n";
    }
    
    out << indent() << "protocol.writeFieldStop()\n";
    out << indent() << "protocol.writeStructEnd()\n";
    out << scope_down();
    out << '\n';
}

string t_cangjie_generator::get_struct_read_method_name(t_type* type) {
    type = get_true_type(type);
    
    if (type->is_base_type()) {
        t_base_type::t_base tbase = ((t_base_type*)type)->get_base();
        switch (tbase) {
        case t_base_type::TYPE_STRING:
            return "readString";
        case t_base_type::TYPE_BOOL:
            return "readBool";
        case t_base_type::TYPE_I8:
            return "readByte";
        case t_base_type::TYPE_I16:
            return "readInt16";
        case t_base_type::TYPE_I32:
            return "readInt32";
        case t_base_type::TYPE_I64:
            return "readInt64";
        case t_base_type::TYPE_DOUBLE:
            return "readFloat64";
        case t_base_type::TYPE_UUID:
            return "readUuid";
        default:
            throw "Unsupported read type: " + t_base_type::t_base_name(tbase);
        }
    }
    
    throw "Unsupported read type: " + type->get_name();
}

string t_cangjie_generator::get_struct_write_method_name(t_type* type) {
    type = get_true_type(type);
    
    if (type->is_base_type()) {
        t_base_type::t_base tbase = ((t_base_type*)type)->get_base();
        switch (tbase) {
        case t_base_type::TYPE_STRING:
            return "writeFieldString";
        case t_base_type::TYPE_BOOL:
            return "writeFieldBool";
        case t_base_type::TYPE_I8:
            return "writeFieldByte";
        case t_base_type::TYPE_I16:
            return "writeFieldInt16";
        case t_base_type::TYPE_I32:
            return "writeFieldInt32";
        case t_base_type::TYPE_I64:
            return "writeFieldInt64";
        case t_base_type::TYPE_DOUBLE:
            return "writeFieldFloat64";
        case t_base_type::TYPE_UUID:
            return "writeFieldUuid";
        default:
            throw "Unsupported write type: " + t_base_type::t_base_name(tbase);
        }
    }
    
    throw "Unsupported write type: " + type->get_name();
}
