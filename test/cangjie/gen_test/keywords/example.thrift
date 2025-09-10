namespace cangjie gen_test.keywords

// Built-in Cangjie types as enum values
enum Builtins {
  Int8 = 1,
  Int16 = 2,
  Int32 = 3,
  Int64 = 4,
  IntNative = 5,
  UInt8 = 6,
  UInt16 = 7,
  UInt32 = 8,
  UInt64 = 9,
  UIntNative = 10,
  Float16 = 11,
  Float32 = 12,
  Float64 = 13,
  Rune = 14,
  Bool = 15,
  Nothing = 16,
  Unit = 17,
  VArray = 18,
  This = 19
}

// Cangjie keywords as enum values (excluding Thrift-reserved identifiers: enum, struct)
enum CJKeywords {
  package = 1,
  import = 2,
  class = 3,
  interface = 4,
  func = 5,
  macro = 6,
  quote = 7,
  let = 8,
  var = 9,
  type = 10,
  init = 11,
  this = 12,
  super = 13,
  if = 14,
  else = 15,
  case = 16,
  try = 17,
  catch = 18,
  finally = 19,
  for = 20,
  do = 21,
  while = 22,
  throw = 23,
  return = 24,
  continue = 25,
  break = 26,
  in = 27,
  match = 28,
  where = 29,
  extend = 30,
  with = 31,
  prop = 32,
  static = 33,
  public = 34,
  private = 35,
  internal = 36,
  protected = 37,
  override = 38,
  redef = 39,
  abstract = 40,
  sealed = 41,
  open = 42,
  foreign = 43,
  inout = 44,
  mut = 45,
  unsafe = 46,
  operator = 47,
  spawn = 48,
  synchronized = 49,
  is = 50,
  as = 51,
  main = 52
}

// Struct using Cangjie keywords as field names
struct Words {
  1: required i32 package,
  2: required i32 import,
  3: required i32 class,
  4: required i32 interface,
  5: required i32 func,
  6: required i32 macro,
  7: required i32 quote,
  8: required i32 let,
  9: required i32 var,
  10: required i32 type,
  11: required i32 init,
  12: required i32 this,
  13: required i32 super,
  14: required i32 if,
  15: required i32 else,
  16: required i32 case,
  17: required i32 try,
  18: required i32 catch,
  19: required i32 finally,
  20: required i32 for,
  21: required i32 do,
  22: required i32 while,
  23: required i32 throw,
  24: required i32 return,
  25: required i32 continue,
  26: required i32 break,
  27: required i32 in,
  28: required i32 match,
  29: required i32 where,
  30: required i32 extend,
  31: required i32 with,
  32: required i32 prop,
  33: required i32 static,
  34: required i32 public,
  35: required i32 private,
  36: required i32 internal,
  37: required i32 protected,
  38: required i32 override,
  39: required i32 redef,
  40: required i32 abstract,
  41: required i32 sealed,
  42: required i32 open,
  43: required i32 foreign,
  44: required i32 inout,
  45: required i32 mut,
  46: required i32 unsafe,
  47: required i32 operator,
  48: required i32 spawn,
  49: required i32 synchronized,
  50: required i32 is,
  51: required i32 as,
  52: required i32 main,

  // Built-ins as field names
  60: required i32 Int8,
  61: required i32 Int16,
  62: required i32 Int32,
  63: required i32 Int64,
  64: required i32 IntNative,
  65: required i32 UInt8,
  66: required i32 UInt16,
  67: required i32 UInt32,
  68: required i32 UInt64,
  69: required i32 UIntNative,
  70: required i32 Float16,
  71: required i32 Float32,
  72: required i32 Float64,
  73: required i32 Rune,
  74: required i32 Bool,
  75: required i32 Nothing,
  76: required i32 Unit,
  77: required i32 VArray,
  78: required i32 This
}

// Exception using flow-control keywords
exception TryCatch {
  1: required string try,
  2: optional string catch,
  3: optional string finally
}

// Service using keywords as method and parameter names
service Api {
  void main(1: i32 public, 2: i32 private, 3: i32 protected)
  void class(1: i32 interface, 2: i32 func, 3: i32 macro)
  void control(1: i32 if, 2: i32 else, 3: i32 while, 4: i32 for, 5: i32 do)
  void flow(1: i32 return, 2: i32 break, 3: i32 continue, 4: i32 throw)
  void matchAll(1: i32 match, 2: i32 case, 3: i32 where)
  void modifiers(1: i32 abstract, 2: i32 sealed, 3: i32 open, 4: i32 override, 5: i32 static)
  void interop(1: i32 foreign, 2: i32 unsafe, 3: i32 operator)
  void concur(1: i32 spawn, 2: i32 synchronized)
  void typing(1: i32 is, 2: i32 as, 3: i32 in, 4: i32 with, 5: i32 extend, 6: i32 prop)
  void vars(1: i32 let, 2: i32 var, 3: i32 mut, 4: i32 inout)
}

// Containers with field names that are Cangjie keywords
struct KWCollections {
  // list element type
  1: required list<i32> for
  2: required list<string> return

  // set element type
  3: required set<string> class
  4: required set<i32> super

  // map key/value types
  5: required map<string, i32> else
  6: required map<i32, string> try

  // containers of enum with keyword-shaped values
  7: optional list<CJKeywords> match
  8: optional set<CJKeywords> where
  9: optional map<CJKeywords, string> case
}
