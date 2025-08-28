namespace * exception_example

/**
 * An example of the exception with collections
 */
exception ExceptionWithCollections {
  1: i32             intField
  2: string          stringField
  3: set<string>     setField
  4: map<string,i32> mapField
  5: list<i64>       listField
}
