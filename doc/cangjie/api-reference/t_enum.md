# TEnum

Interface for Thrift enum types. Provides serialization, comparison, and hashing capabilities for enums. Enums are serialized as 32-bit integers in Thrift protocol.

## Interface Declaration

```cangjie
public interface TEnum<T> <: TSerializable<T> & Comparable<T> & Hashable 
where T <: TEnum<T>
```

**Type Parameters:**
- `T` - the enum type that implements this interface

**Constraints:**
- `T` must implement `TEnum<T>` (self-referential constraint)

## Properties

### `rawValue: Int32`

The raw integer value of this enum constant.

**Returns:**
- `Int32` - the underlying integer representation of the enum value

## Static Methods

### `thriftType(): TType`

Returns the Thrift type for enums (always I32).

**Returns:**
- `TType` - TType.I32

### `read(protocol: TProtocol): T`

Read an enum value from the protocol.

**Parameters:**
- `protocol: TProtocol` - the protocol to read from

**Returns:**
- `T` - the enum value

**Throws:**
- `TProtocolException` - if the value is not valid for this enum

### `findByValue(value: Int32): ?T`

Find an enum constant by its raw integer value. Must be implemented by enum types.

**Parameters:**
- `value: Int32` - the raw integer value to look up

**Returns:**
- `?T` - the enum constant if found, None otherwise

## Instance Methods

### Serialization

#### `write(protocol: TProtocol): Unit`

Write this enum value to the protocol.

**Parameters:**
- `protocol: TProtocol` - the protocol to write to

### Comparison

#### `compare(other: T): Ordering`

Compare this enum value with another based on their raw integer values.

**Parameters:**
- `other: T` - the enum value to compare with

**Returns:**
- `Ordering` - LT, EQ, or GT based on raw value comparison

### Hashing

#### `hashCode(): Int64`

Compute a hash code for this enum value based on its raw integer value.

**Returns:**
- `Int64` - the hash code

### String Conversion

#### `toString(): String`

Convert this enum value to its string representation. Must be implemented by enum types.

**Returns:**
- `String` - the string representation of the enum value

## Implementation Requirements

Types implementing `TEnum` must:
1. Provide a `rawValue` property of type `Int32`
2. Implement `findByValue(value: Int32): ?T` to map integers to enum constants
3. Implement `toString(): String` for string representation
4. Inherit default implementations of `write()`, `read()`, `compare()`, and `hashCode()`

## Usage Example

```cangjie
// Example enum implementing TEnum
public enum Operation <: TEnum<Operation> {
    | ADD
    | SUBTRACT
    | MULTIPLY
    | DIVIDE
    
    public prop rawValue: Int32 {
        get() {
            match (this) {
                case ADD => 1
                case SUBTRACT => 2
                case MULTIPLY => 3
                case DIVIDE => 4
            }
        }
    }
    
    public static func findByValue(value: Int32): ?Operation {
        match (value) {
            case 1 => Some(ADD)
            case 2 => Some(SUBTRACT)
            case 3 => Some(MULTIPLY)
            case 4 => Some(DIVIDE)
            case _ => None
        }
    }
    
    public func toString(): String {
        match (this) {
            case ADD => "ADD"
            case SUBTRACT => "SUBTRACT"
            case MULTIPLY => "MULTIPLY"
            case DIVIDE => "DIVIDE"
        }
    }
}

// Usage
let op = Operation.ADD
let proto: TProtocol = ...

// Write enum to protocol
op.write(proto)

// Read enum from protocol
let readOp = Operation.read(proto)

// Compare enums
if (op.compare(readOp) == Ordering.EQ) {
    println("Same operation")
}
```

## Notes

- Enums are always serialized as 32-bit integers in Thrift protocol
- Invalid enum values during deserialization throw `TProtocolException`
- The default `hashCode()` implementation uses the raw integer value
- Comparison is performed on raw integer values, not enum declaration order
- The interface provides type-safe enum serialization while maintaining Thrift compatibility

