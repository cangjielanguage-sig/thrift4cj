# TProtocolUtil

Utility class with static methods for interacting with protocol data streams. Provides utility functions for working with Thrift protocols, including skipping over data elements and managing recursive depth limits to prevent stack overflow during complex data structure traversal.

## Class Declaration

```cangjie
public class TProtocolUtil
```

## Static Methods

### Configuration

#### `setMaxSkipDepth(depth: Int32): Unit`

Specify the maximum recursive depth that the skip function will traverse before throwing a TException.

**Parameters:**
- `depth: Int32` - the maximum recursive depth. A value of 2 would allow the skip function to skip a structure or collection with basic children, but it would not permit skipping a struct that had a field containing a child struct. A value of 1 would only allow skipping of simple types and empty structs/collections

#### `getMaxSkipDepth(): Int32`

Get the maximum recursive depth for skip operations.

**Returns:**
- `Int32` - the current maximum skip depth (default: Int32.Max)

### Skip Operations

#### `skip(prot: TProtocol, dataType: TType): Unit`

Skip over the next data element from the provided input TProtocol object.

**Parameters:**
- `prot: TProtocol` - the protocol object to read from
- `dataType: TType` - the next value will be interpreted as this TType value

#### `skip(prot: TProtocol, dataType: TType, maxDepth: Int32): Unit`

Skip over the next data element from the provided input TProtocol object with explicit depth limit.

**Parameters:**
- `prot: TProtocol` - the protocol object to read from
- `dataType: TType` - the next value will be interpreted as this TType value
- `maxDepth: Int32` - this function will only skip complex objects to this recursive depth, to prevent stack overflow

**Throws:**
- `TException` - if the maximum skip depth is exceeded

## Purpose

TProtocolUtil provides essential utilities for:
- Skipping unknown or unwanted fields in protocol streams
- Protecting against stack overflow from deeply nested structures
- Handling forward compatibility (ignoring unknown fields)
- Reading past data without deserializing it

## Usage Examples

### Basic Skip

```cangjie
// Skip an unknown field
let field = protocol.readFieldBegin()
if (field.fieldId == -1) {
    // Unknown field, skip it
    TProtocolUtil.skip(protocol, field.fieldType)
}
protocol.readFieldEnd()
```

### Skip Unknown Fields in Struct

```cangjie
public func read(protocol: TProtocol): MyStruct {
    protocol.readStructBegin()
    
    var field1: ?String = None
    var field2: ?Int32 = None
    
    while (true) {
        let field = protocol.readFieldBegin()
        if (field.fieldType == TType.STOP) {
            break
        }
        
        match (field.fieldId) {
            case 1 => field1 = protocol.readString()
            case 2 => field2 = protocol.readInt32()
            case _ => {
                // Skip unknown field (forward compatibility)
                TProtocolUtil.skip(protocol, field.fieldType)
            }
        }
        protocol.readFieldEnd()
    }
    
    protocol.readStructEnd()
    return MyStruct(field1.getOrThrow(), field2.getOrThrow())
}
```

### Configure Skip Depth

```cangjie
// Prevent deep recursion attacks
TProtocolUtil.setMaxSkipDepth(64)

// Skip with configured limit
try {
    TProtocolUtil.skip(protocol, TType.STRUCT)
} catch (e: TException) {
    println("Structure too deeply nested")
}

// Restore default
TProtocolUtil.setMaxSkipDepth(Int32.Max)
```

### Skip with Custom Depth

```cangjie
// Skip but limit to shallow structures
TProtocolUtil.skip(protocol, TType.STRUCT, maxDepth: 3)

// Skip with very low limit
TProtocolUtil.skip(protocol, field.fieldType, maxDepth: 1)
```

## Supported Types

### Simple Types (Depth 0)
- `TType.BOOL` - reads and discards boolean
- `TType.BYTE` - reads and discards byte
- `TType.I16` - reads and discards Int16
- `TType.I32` - reads and discards Int32
- `TType.I64` - reads and discards Int64
- `TType.DOUBLE` - reads and discards Float64
- `TType.UUID` - reads and discards UUID
- `TType.STRING` - reads and discards string/binary
- `TType.STOP` - marker, nothing to read
- `TType.VOID` - no data to read

### Complex Types (Depth N)
- `TType.STRUCT` - recursively skips all fields
- `TType.MAP` - recursively skips all key-value pairs
- `TType.LIST` - recursively skips all elements
- `TType.SET` - recursively skips all elements

## Depth Calculation

```cangjie
// Depth examples:

// Depth 1: Can skip simple types and empty containers
// ✓ int, string, bool
// ✓ empty list, empty map, empty struct
// ✗ struct with fields, list with elements

// Depth 2: Can skip containers with simple elements
// ✓ list<int>
// ✓ map<string, int>
// ✓ struct { int field; string name; }
// ✗ struct { list<int> items; }

// Depth 3: Can skip containers with one level of nesting
// ✓ list<list<int>>
// ✓ struct { list<string> tags; }
// ✗ struct { list<list<string>> matrix; }
```

## Security Considerations

### Prevent DoS Attacks

```cangjie
// Malicious client could send deeply nested structures
// to cause stack overflow

// Before reading untrusted data:
TProtocolUtil.setMaxSkipDepth(64)

// Process request
try {
    processor.process(inputProtocol, outputProtocol)
} catch (e: TException) {
    if (e.message.contains("Maximum skip depth")) {
        println("Rejected deeply nested structure")
    }
}
```

### Resource Limits

```cangjie
// Combine with TConfiguration for comprehensive protection
let config = TConfigurationBuilder()
    .setMaxMessageSize(10_000_000)
    .setMaxFrameSize(16_384_000)
    .setRecursionLimit(64)
    .build()

TProtocolUtil.setMaxSkipDepth(config.recursionLimit)
```

## Common Patterns

### Partial Deserialization

```cangjie
// Read only specific fields, skip the rest
public func readIdAndName(protocol: TProtocol): (Int32, String) {
    protocol.readStructBegin()
    
    var id: ?Int32 = None
    var name: ?String = None
    
    while (true) {
        let field = protocol.readFieldBegin()
        if (field.fieldType == TType.STOP) {
            break
        }
        
        match (field.fieldId) {
            case 1 => id = protocol.readInt32()
            case 2 => name = protocol.readString()
            case _ => TProtocolUtil.skip(protocol, field.fieldType)
        }
        protocol.readFieldEnd()
    }
    
    protocol.readStructEnd()
    return (id.getOrThrow(), name.getOrThrow())
}
```

### Forward Compatibility

```cangjie
// Older client reading newer server response
// Server added field 3, but client only knows about 1 and 2

// Client code doesn't change - unknown fields are skipped
match (field.fieldId) {
    case 1 => handleField1()
    case 2 => handleField2()
    case _ => TProtocolUtil.skip(protocol, field.fieldType)
    // Field 3 is automatically skipped
}
```

### Conditional Reading

```cangjie
// Skip expensive fields based on flags
public func readUser(protocol: TProtocol, includeDetails: Bool): User {
    protocol.readStructBegin()
    
    var id: ?Int32 = None
    var name: ?String = None
    var details: ?UserDetails = None
    
    while (true) {
        let field = protocol.readFieldBegin()
        if (field.fieldType == TType.STOP) {
            break
        }
        
        match (field.fieldId) {
            case 1 => id = protocol.readInt32()
            case 2 => name = protocol.readString()
            case 3 => {
                if (includeDetails) {
                    details = UserDetails.read(protocol)
                } else {
                    // Skip expensive nested struct
                    TProtocolUtil.skip(protocol, field.fieldType)
                }
            }
            case _ => TProtocolUtil.skip(protocol, field.fieldType)
        }
        protocol.readFieldEnd()
    }
    
    protocol.readStructEnd()
    return User(id.getOrThrow(), name.getOrThrow(), details)
}
```

## Performance Considerations

- Skip is faster than deserializing and discarding
- Simple types: minimal overhead
- Complex types: still must traverse entire structure
- Depth limit prevents unbounded recursion
- Use skip for forward compatibility without performance penalty

## Implementation Details

The skip function:
1. Checks remaining depth budget
2. Matches on data type
3. For simple types: reads and discards value
4. For complex types: recursively processes elements with depth - 1
5. Throws exception if depth limit exceeded

## Error Handling

```cangjie
try {
    TProtocolUtil.skip(protocol, unknownType)
} catch (e: TException) {
    if (e.message.contains("Maximum skip depth")) {
        // Depth limit exceeded
        println("Structure too deeply nested")
    } else {
        // Other protocol error
        println("Failed to skip: ${e.message}")
    }
}
```

## Notes

- Utility class with only static methods (private constructor)
- Default max depth is Int32.Max (effectively unlimited)
- Depth limit is global (affects all skip operations)
- Essential for forward compatibility in Thrift
- Protects against malicious deeply nested structures
- Skip still reads data (just doesn't deserialize)
- Works with any TProtocol implementation
- Thread-safe after initialization (static configuration)
- Used internally by generated code for unknown fields
- Depth is decremented for each level of nesting

