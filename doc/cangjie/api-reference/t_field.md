# TField

Helper class that encapsulates field metadata. Represents a Thrift struct field with name, type, and ID information. Two fields are considered equal if they have the same type and id. This class implements Hashable, Equatable, and ToString interfaces for use in collections and debugging.

## Class Declaration

```cangjie
public class TField <: Hashable & Equatable<TField> & ToString
```

## Properties

### `name: String`

The field name.

### `fieldType: TType`

The Thrift type of the field.

### `id: Int16`

The field ID used in Thrift protocol encoding.

## Constructors

### Default Constructor

```cangjie
public init()
```

Creates a default TField with empty name, STOP type, and zero ID.

### Field Metadata Constructor

```cangjie
public init(name: String, fieldType: TType, id: Int16)
```

Creates a TField with the specified metadata.

**Parameters:**
- `name: String` - the field name
- `fieldType: TType` - the Thrift type of the field
- `id: Int16` - the field ID

## Instance Methods

### `toString(): String`

Returns a string representation of the field.

**Returns:**
- `String` - a formatted string containing field name, type, and ID

**Format:**
```
<TField name:'fieldName' type:I32 field-id:1>
```

### `hashCode(): Int64`

Computes a hash code for the field. The hash code is based on the field's name, type, and ID.

**Returns:**
- `Int64` - a hash code for this field

### `==(other: TField): Bool`

Compares this field with another field for equality. Two fields are considered equal if they have the same type and ID. The field name is not used in equality comparison.

**Parameters:**
- `other: TField` - the other field to compare with

**Returns:**
- `Bool` - true if the fields are equal, false otherwise

## Usage Example

```cangjie
// Create a field for a 32-bit integer field with ID 1
let field1 = TField("userId", TType.I32, 1)

// Create another field with same type and ID but different name
let field2 = TField("user_id", TType.I32, 1)

// These fields are considered equal (name is not used in equality)
if (field1 == field2) {
    println("Fields are equal")  // This will print
}

// Create a field with different ID
let field3 = TField("userName", TType.STRING, 2)

// These fields are not equal
if (field1 != field3) {
    println("Fields are different")  // This will print
}

// Use in collections (thanks to Hashable)
let fieldSet = HashSet<TField>()
fieldSet.add(field1)
fieldSet.add(field2)  // Won't be added due to equality

// String representation for debugging
println(field1.toString())
// Output: <TField name:'userId' type:I32 field-id:1>

// Default field
let defaultField = TField()
// defaultField has: name="", fieldType=STOP, id=0
```

## Equality Semantics

**Important**: Field equality is determined by `fieldType` and `id` only. The `name` property is **not** considered in equality comparison.

```cangjie
let a = TField("firstName", TType.STRING, 1)
let b = TField("lastName", TType.STRING, 1)

// These are equal because they have the same type and ID
a == b  // true
```

This design reflects the Thrift protocol, where field names are not transmitted—only field IDs and types matter for serialization.

## Notes

- Field IDs should be unique within a struct for proper Thrift serialization
- Field names are used for debugging and readability but not for protocol encoding
- The STOP type (default) is used to mark the end of struct fields in protocols
- Hash code includes name for better distribution in hash-based collections
- Reference equality check (`refEq`) is performed first for optimization

