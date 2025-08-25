#include "thrift/generate/cangjie/t_cangjie_generator.h"

/**
 * Converts the parse type to a Cangjie TType enum string
 */
string t_cangjie_generator::type_to_enum(t_type* type, bool qualified) {
  type = get_true_type(type);

  string prefix = qualified ? "TType." : "TType.";

  if (type->is_base_type()) {
    t_base_type::t_base tbase = ((t_base_type*)type)->get_base();
    switch (tbase) {
    case t_base_type::TYPE_VOID:
      throw "NO T_VOID CONSTRUCT";
    case t_base_type::TYPE_STRING:
      if (((t_base_type*)type)->is_binary()) {
        return prefix + "BINARY";
      } else {
        return prefix + "STRING";
      }
    case t_base_type::TYPE_BOOL:
      return prefix + "BOOL";
    case t_base_type::TYPE_I8:
      return prefix + "BYTE";
    case t_base_type::TYPE_I16:
      return prefix + "I16";
    case t_base_type::TYPE_I32:
      return prefix + "I32";
    case t_base_type::TYPE_I64:
      return prefix + "I64";
    case t_base_type::TYPE_DOUBLE:
      return prefix + "DOUBLE";
    case t_base_type::TYPE_UUID:
      return prefix + "UUID";
    default:
      throw "compiler error: unhandled base type " + t_base_type::t_base_name(tbase);
    }
  } else if (type->is_enum()) {
    return prefix + "I32";
  } else if (type->is_struct() || type->is_xception()) {
    return prefix + "STRUCT";
  } else if (type->is_map()) {
    return prefix + "MAP";
  } else if (type->is_set()) {
    return prefix + "SET";
  } else if (type->is_list()) {
    return prefix + "LIST";
  }

  throw "INVALID TYPE IN type_to_enum: " + type->get_name();
}
