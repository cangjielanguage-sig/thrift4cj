#include "thrift/generate/cangjie/t_cangjie_generator.h"

void t_cangjie_generator::generate_struct(t_struct* tstruct) {
    generate_struct_or_exception(tstruct, false);
}

void t_cangjie_generator::generate_xception(t_struct* txception) {
	generate_struct_or_exception(txception, true);
}

void t_cangjie_generator::generate_struct_or_exception(t_struct* tstruct, bool is_exception) {
    int ic = indent_count();
    ofstream_with_content_based_conditional_update out;
    create_new_source_file(out, tstruct->get_name());
    generate_struct_imports(out, tstruct, is_exception);
    reset_indent();
    generate_struct_declaration(out, tstruct, is_exception);
		out << scope_up();
    generate_struct_fields(out, tstruct);
    generate_struct_default_constructor(out, tstruct);
    generate_struct_constructor(out, tstruct);
    generate_struct_equals_operator(out, tstruct);
    generate_struct_hashcode_method(out, tstruct);
    generate_struct_read_method(out, tstruct);
    generate_struct_write_method(out, tstruct);
    out << scope_down();
    out.close();
    indent_validate(ic, is_exception ? "generate_xception" : "generate_struct");
}

void t_cangjie_generator::generate_package_declaration(ostream& out) {
  out << get_package_declaration();
}

void t_cangjie_generator::generate_struct_imports(ostream& out, t_struct* tstruct, bool is_exception) {
  generate_package_declaration(out);
  out << "import thrift4cj.TType\n";
  out << "import thrift4cj.TField\n";
  out << "import thrift4cj.TProtocol\n";
  out << "import thrift4cj.TProtocolException\n";
  out << "import thrift4cj.TProtocolUtil\n";
  
  if (is_exception) {
    out << "import thrift4cj.TException\n";
  }
  
  // Check for collections, enums, and UUID imports
  const vector<t_field*>& members = tstruct->get_members();
  bool has_enum = false;
  bool has_list = false;
  bool has_map = false;
  bool has_set = false;
  bool has_uuid = false;
  
  for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
    t_field* field = *member_iter;
    t_type* field_type = get_true_type(field->get_type());
    if (field_type->is_enum()) {
      has_enum = true;
    } else if (field_type->is_list()) {
      has_list = true;
    } else if (field_type->is_map()) {
      has_map = true;
    } else if (field_type->is_set()) {
      has_set = true;
    } else if (field_type->is_base_type()) {
      t_base_type* base_type = (t_base_type*)field_type;
      if (base_type->get_base() == t_base_type::TYPE_UUID) {
        has_uuid = true;
      }
    }
  }
  
  if (has_enum) {
    out << "import thrift4cj.TEnum\n";
  }
  if (has_list) {
    out << "import thrift4cj.TList\n";
  }
  if (has_map) {
    out << "import thrift4cj.TMap\n";
  }
  if (has_set) {
    out << "import thrift4cj.TSet\n";
  }
  if (has_uuid) {
    out << "import thrift4cj.UUID\n";
  }
  
  out << "\n";
}

void t_cangjie_generator::generate_struct_declaration(ostream& out, t_struct* tstruct, bool is_exception) {
    // Generate documentation comment if available
    generate_doc_comment(out, tstruct);
    
    out << indent() << "public class " << get_type_name(tstruct, false);
    if (is_exception) {
        out << " <: TException & Equatable<" << get_type_name(tstruct, false) << "> & Hashable";
    } else {
        out << " <: Equatable<" << get_type_name(tstruct, false) << "> & Hashable";
    }
}

void t_cangjie_generator::generate_struct_fields(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        
        // Generate field documentation comment if available
        generate_doc_comment(out, field);
        
        bool is_optional = field->get_req() == t_field::T_OPTIONAL;
        string field_type = get_type_name(field->get_type(), is_optional);
        out << indent() << "public var " << normalize_name(field->get_name()) 
            << ": " << field_type << '\n';
    }
    out << '\n';
}

void t_cangjie_generator::generate_struct_default_constructor(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    // Check if any field has default values
    bool has_defaults = false;
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        if (field->get_value() != nullptr) {
            has_defaults = true;
            break;
        }
    }
    
    // Only generate default constructor if there are default values
    if (!has_defaults) {
        return;
    }
    
    out << indent() << "public init()" << scope_up();
    
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        string field_name = normalize_name(field->get_name());
        
        if (field->get_value() != nullptr) {
            // Field has default value - use it
            out << indent() << "this." << field_name << " = ";
            render_const_value(out, field->get_type(), field->get_value());
            out << '\n';
        } else {
            // Field doesn't have default value - we need to initialize with something
            t_type* field_type = get_true_type(field->get_type());
            out << indent() << "this." << field_name << " = ";
            
            if (field_type->is_base_type()) {
                t_base_type::t_base tbase = ((t_base_type*)field_type)->get_base();
                switch (tbase) {
                case t_base_type::TYPE_STRING:
                    out << "\"\"";
                    break;
                case t_base_type::TYPE_BOOL:
                    out << "false";
                    break;
                case t_base_type::TYPE_I8:
                case t_base_type::TYPE_I16:
                case t_base_type::TYPE_I32:
                case t_base_type::TYPE_I64:
                    out << "0";
                    break;
                case t_base_type::TYPE_DOUBLE:
                    out << "0.0";
                    break;
                case t_base_type::TYPE_UUID:
                    out << "UUID()"; // Random UUID
                    break;
                default:
                    throw "Unsupported default type: " + t_base_type::t_base_name(tbase);
                }
            } else if (field_type->is_container()) {
                out << get_type_name(field->get_type(), false) << "()";
            } else {
                // For complex types, we'll leave them uninitialized in default constructor
                // The parametrized constructor should be used instead
                continue;
            }
            out << '\n';
        }
    }
    
    out << scope_down();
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
    
    if (members.empty()) {
        // Empty struct/exception - all instances are equal
        out << indent() << "return true\n";
    } else {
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
    }
    
    out << scope_down();
    out << '\n';
}

void t_cangjie_generator::generate_struct_hashcode_method(ostream& out, t_struct* tstruct) {
    const vector<t_field*>& members = tstruct->get_members();
    
    out << indent() << "public func hashCode(): Int64" << scope_up();
    
    if (members.empty()) {
        // Empty struct/exception - return constant hash
        out << indent() << "return 1\n";
    } else {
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
    }
    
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
        } else if (field_type->is_container()) {
						// Read container types (TSet, TMap, TList)
            out << field_name << " = " << get_type_name(field->get_type(), false) << ".read(protocol)\n";
        } else {
						// Read the primitive type
            out << field_name << " = protocol." << get_struct_read_method_name(field->get_type()) << "()\n";
        }
    }
    
    out << indent() << "case (_, _) => TProtocolUtil.skip(protocol, field.fieldType)\n";
    out << scope_down();
    out << indent() << "protocol.readFieldEnd()\n";
    out << scope_down();
    out << indent() << "protocol.readStructEnd()\n";
    out << '\n';
    
    for (auto member_iter = members.begin(); member_iter != members.end(); ++member_iter) {
        t_field* field = *member_iter;
        
        // Check if field is required (explicit required or default)
        bool is_required = (field->get_req() == t_field::T_REQUIRED);
        bool is_optional = (field->get_req() == t_field::T_OPTIONAL);
        
        // If field is neither explicitly required nor optional, treat it as required (default)
        if (!is_required && !is_optional) {
            is_required = true;
        }
        
        if (is_required) {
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
        
        // Debug: check field requirement type
        bool is_required = (field->get_req() == t_field::T_REQUIRED);
        bool is_optional = (field->get_req() == t_field::T_OPTIONAL);
        
        // If field is neither explicitly required nor optional, treat it as required (default)
        if (!is_required && !is_optional) {
            is_required = true;
        }
        
        if (is_required) {
            out << indent() << field_name << ".getOrThrow()";
        } else {
            // For optional fields, pass the Optional value directly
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
        auto field_type = get_true_type(field->get_type());
        
        if (field_type->is_container()) {
            // For container types, use TField syntax
            string ttype = get_type_enum_value(field->get_type());
            out << indent() << "protocol.writeFieldBegin(TField(\"" << field_name << "\", " << ttype << ", " << field->get_key() << "))\n";
            out << indent() << "this." << field_name << ".write(protocol)\n";
            out << indent() << "protocol.writeFieldEnd()\n";
        } else {
            // For primitive and enum types, use protocol.writeFieldXXX
            string write_method = get_struct_write_method_name(field->get_type());
            out << indent() << "protocol." << write_method << "(" << field->get_key() 
                << ", \"" << field_name << "\", this." << field_name << ")\n";
        }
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

void t_cangjie_generator::generate_doc_comment(ostream& out, t_doc* tdoc) {
    if (!tdoc->has_doc()) {
        return;
    }
    
    string doc = tdoc->get_doc();
    
    // Remove trailing newlines
    while (!doc.empty() && (doc.back() == '\n' || doc.back() == '\r')) {
        doc.pop_back();
    }
    
    if (doc.empty()) {
        return;
    }
    
    out << indent() << "/**\n";
    
    // Split into lines and add proper indentation
    stringstream ss(doc);
    string line;
    while (getline(ss, line)) {
        out << indent() << " * " << line << "\n";
    }
    
    out << indent() << " */\n";
}
