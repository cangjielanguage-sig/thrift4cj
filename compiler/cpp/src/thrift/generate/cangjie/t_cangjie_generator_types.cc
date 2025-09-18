#include "thrift/generate/cangjie/t_cangjie_generator.h"

string t_cangjie_generator::get_type_name(t_type* ttype, bool is_optional, bool is_forced) {
  (void)is_forced; // Suppress unused parameter warning
  string result = "";

  if (is_optional) {
    result += "?";
  }

  if (ttype->is_base_type()) {
    result += get_base_type_name((t_base_type*)ttype);
  } else if (ttype->is_map()) {
    t_map* map = (t_map*)ttype;
    result += "TMap<" + get_type_name(map->get_key_type()) + ", "
              + get_type_name(map->get_val_type()) + ">";
  } else if (ttype->is_set()) {
    t_set* set = (t_set*)ttype;
    result += "TSet<" + get_type_name(set->get_elem_type()) + ">";
  } else if (ttype->is_list()) {
    t_list* list = (t_list*)ttype;
    result += "TList<" + get_type_name(list->get_elem_type()) + ">";
  } else if (ttype->is_typedef()) {
    t_typedef* ttypedef = (t_typedef*)ttype;
    t_type* truetype = ttypedef->get_true_type();
    if (truetype == nullptr) {
      throw "Unresolved forward declaration: " + ttypedef->get_symbolic();
    } else {
      return get_type_name(truetype, false, false);
    }
  } else {
    result += get_safe_type_identifier(ttype->get_name());
  }

  return result;
}

string t_cangjie_generator::get_const_type_name(t_type* ttype) {
  ttype = get_true_type(ttype);

  if (ttype->is_base_type()) {
    auto b = (t_base_type*)ttype;
    if (b->get_base() == t_base_type::TYPE_STRING && b->is_binary()) {
      return "Data";
    }
    return get_base_type_name(b);
  } else if (ttype->is_enum()) {
    return get_safe_type_identifier(ttype->get_name());
  } else if (ttype->is_map()) {
    t_map* map = (t_map*)ttype;
    return "TMap<" + get_const_type_name(map->get_key_type()) + ", "
           + get_const_type_name(map->get_val_type()) + ">";
  } else if (ttype->is_set()) {
    t_set* set = (t_set*)ttype;
    return "TSet<" + get_const_type_name(set->get_elem_type()) + ">";
  } else if (ttype->is_list()) {
    t_list* list = (t_list*)ttype;
    return "TList<" + get_const_type_name(list->get_elem_type()) + ">";
  } else {
    return get_safe_type_identifier(ttype->get_name());
  }
}

string t_cangjie_generator::get_base_type_name(t_base_type* type) {
  t_base_type::t_base tbase = type->get_base();

  switch (tbase) {
  case t_base_type::TYPE_VOID:
    return "Void";
  case t_base_type::TYPE_STRING:
    if (type->is_binary()) {
      return "Data";
    } else {
      return "String";
    }
  case t_base_type::TYPE_BOOL:
    return "Bool";
  case t_base_type::TYPE_I8:
    return "Int8";
  case t_base_type::TYPE_I16:
    return "Int16";
  case t_base_type::TYPE_I32:
    return "Int32";
  case t_base_type::TYPE_I64:
    return "Int64";
  case t_base_type::TYPE_DOUBLE:
    return "Float64";
  case t_base_type::TYPE_UUID:
    return "UUID";
  default:
    throw "compiler error: no Cangjie name for base type " + t_base_type::t_base_name(tbase);
  }
}
