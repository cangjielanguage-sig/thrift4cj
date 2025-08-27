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
  out << "import thrift4cj.TProtocolException\n";
  
  // Check if any field is an enum and add TEnum import
  const vector<t_field*>& members = tstruct->get_members();
  for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
    t_field* field = *member_iter;
    t_type* field_type = get_true_type(field->get_type());
    if (field_type->is_enum()) {
      out << "import thrift4cj.TEnum\n";
      break; // Only need to import once
    }
  }
  
  out << "\n";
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
    
		// public operator func ==(other: StructType): Bool
    out << indent() << "public operator func ==(other: " << get_type_name(tstruct, false) << "): Bool" << scope_up();
    out << indent() << "return ";
    
    auto i  = 0;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        if (i != 0) {
					if (i == 1)
						indent_up(); // Start indenting for the second field
					out << " &&\n" << indent();
				}

				// this.fieldName == other.fieldName
        auto field_name = normalize_name((*member_iter)->get_name());
        out << "this." << field_name << " == other." << field_name;
				i ++;
    }

		if (i >= 2)
			indent_down();

		out << '\n';
    out << scope_down();
    out << '\n';
}

void t_cangjie_generator::generate_struct_hashcode_method(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public func hashCode(): Int64" << scope_up();
    out << indent() << "var hasher = DefaultHasher()\n";
    out << indent() << "var hash: Int64 = ";
    
    auto i  = 0;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
			if (i != 0) {
				if (i == 1)
					indent_up(); // Start indenting for the second field
				out << " ^\n" << indent();
			}

			auto field_name = normalize_name((*member_iter)->get_name());
			out << "this." << field_name << ".hashCode()";
			i ++;
    }

		if (i >= 2)
			indent_down();

    out << '\n';
    out << indent() << "hasher.write(hash)\n";
    out << indent() << "return hasher.finish()\n";
    out << scope_down();
    out << '\n';
}

void t_cangjie_generator::generate_struct_read_method(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public static func read(protocol: TProtocol): " << get_type_name(tstruct, false) << scope_up();
    
		// Generate set of optional variables equal to the set of structure fields
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        auto field = *member_iter;
        string field_type = get_type_name(field->get_type(), true);
        out << indent() << "var " << normalize_name(field->get_name()) << ": " << field_type << " = None\n";
    }
    out << '\n';
    
    out << indent() << "protocol.readStructBegin()\n";
    out << indent() << "while (true)" << scope_up();
    out << indent() << "let field = protocol.readFieldBegin()\n";
    out << indent() << "match ((field.id, field.fieldType))" << scope_up();
    out << indent() << "case (_, TType.STOP) => break\n";
    
		// Generate the sequence of "case" statements
		// case (<ID>, TType.<FIELDTYPE>) => <FIELDNAME> = protocol.read<TYPE>()
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        auto* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        string ttype = get_type_enum_value(field->get_type());
        
        out << indent() << "case (" << field->get_key() << ", " << ttype << ") => ";
        
        auto field_type = get_true_type(field->get_type());
        if (field_type->is_enum()) {
						// Read the enum type
            out << field_name << " = " << normalize_name(field_type->get_name()) << ".fromInt32(protocol.readInt32())\n";
        } else {
						// Read the primitive type
            out << field_name << " = protocol." << get_struct_read_method_name(field->get_type()) << "()\n";
        }
    }
    
    out << indent() << "case (_, _) => () //protocol.skip(unknownType)\n";
    out << scope_down();
    out << indent() << "protocol.readFieldEnd()\n";
    out << scope_down();
    out << indent() << "protocol.readStructEnd()\n";
    out << '\n';
    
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
		indent_up();
    auto first = true;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        if (!first) out << ",\n";
        first = false;
        
        auto field = *member_iter;
        auto field_name = normalize_name(field->get_name());
        
        if (field->get_req() == t_field::T_REQUIRED) {
            out << indent() << field_name << ".getOrThrow()";
        } else {
            out << indent() << field_name;
        }
    }
		indent_down();
    out << '\n' << indent() << ")\n";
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
    } else if (type->is_enum()) {
        return "enum_read_special"; // Special marker for enum reading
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
    } else if (type->is_enum()) {
        return "writeFieldEnum";
    }
    
    throw "Unsupported write type: " + type->get_name();
}
