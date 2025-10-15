# TProtocolException

Protocol-level exceptions for Thrift operations. Represents various types of protocol errors that can occur during message parsing, validation, and data processing.

## Class Declaration

```cangjie
public class TProtocolException <: TException
```

## Constants

### Exception Type Constants

```cangjie
public static let UNKNOWN: Int32 = 0
public static let INVALID_DATA: Int32 = 1
public static let NEGATIVE_SIZE: Int32 = 2
public static let SIZE_LIMIT: Int32 = 3
public static let BAD_VERSION: Int32 = 4
public static let NOT_IMPLEMENTED: Int32 = 5
public static let DEPTH_LIMIT: Int32 = 6
```

### Exception Types Explained

- **UNKNOWN (0)**: Unspecified protocol error
- **INVALID_DATA (1)**: Malformed or invalid data encountered during parsing
- **NEGATIVE_SIZE (2)**: Negative size value where positive expected
- **SIZE_LIMIT (3)**: Size exceeds configured limits
- **BAD_VERSION (4)**: Protocol version mismatch or unsupported version
- **NOT_IMPLEMENTED (5)**: Feature or type not implemented
- **DEPTH_LIMIT (6)**: Nesting depth exceeds configured limits

## Constructors

### Default Constructor

```cangjie
init()
```

Creates a default TProtocolException with UNKNOWN type.

### Type Constructor

```cangjie
init(exceptionType: Int32)
```

Creates a TProtocolException with the specified exception type.

**Parameters:**
- `exceptionType: Int32` - the type of exception (e.g., INVALID_DATA, BAD_VERSION)

### Type and Message Constructor

```cangjie
init(exceptionType: Int32, message: String)
```

Creates a TProtocolException with type and message.

**Parameters:**
- `exceptionType: Int32` - the type of exception
- `message: String` - the error message

### Message Constructor

```cangjie
public init(message: String)
```

Creates a TProtocolException with just a message (UNKNOWN type).

**Parameters:**
- `message: String` - the error message

## Instance Methods

### `getType(): Int32`

Gets the exception type code.

**Returns:**
- `Int32` - the exception type (one of the static constants)

## Usage Example

```cangjie
// Throw with type and message
throw TProtocolException(
    TProtocolException.INVALID_DATA,
    "Invalid field type encountered"
)

// Throw with just message (UNKNOWN type)
throw TProtocolException("Protocol error occurred")

// Catch and handle
try {
    protocol.readMessageBegin()
} catch (e: TProtocolException) {
    match (e.getType()) {
        case TProtocolException.INVALID_DATA =>
            println("Invalid data: ${e.message}")
        case TProtocolException.BAD_VERSION =>
            println("Version mismatch: ${e.message}")
        case TProtocolException.SIZE_LIMIT =>
            println("Size limit exceeded: ${e.message}")
        case _ =>
            println("Protocol error: ${e.message}")
    }
}
```

## Common Scenarios

### INVALID_DATA

```cangjie
// Malformed JSON
throw TProtocolException(
    TProtocolException.INVALID_DATA,
    "Unexpected character at position 42"
)

// Invalid enum value
throw TProtocolException(
    TProtocolException.INVALID_DATA,
    "Invalid enum value: 99"
)

// Unexpected field type
throw TProtocolException(
    TProtocolException.INVALID_DATA,
    "Expected STRING but got I32"
)
```

### NEGATIVE_SIZE

```cangjie
// Negative string length
if (size < 0) {
    throw TProtocolException(
        TProtocolException.NEGATIVE_SIZE,
        "Negative string length: ${size}"
    )
}

// Negative collection size
if (count < 0) {
    throw TProtocolException(
        TProtocolException.NEGATIVE_SIZE,
        "Negative collection size: ${count}"
    )
}
```

### SIZE_LIMIT

```cangjie
// Message too large
if (messageSize > maxMessageSize) {
    throw TProtocolException(
        TProtocolException.SIZE_LIMIT,
        "Message size ${messageSize} exceeds limit ${maxMessageSize}"
    )
}

// String too long
if (stringLength > maxStringLength) {
    throw TProtocolException(
        TProtocolException.SIZE_LIMIT,
        "String length exceeds limit"
    )
}
```

### BAD_VERSION

```cangjie
// Version mismatch
if (version != EXPECTED_VERSION) {
    throw TProtocolException(
        TProtocolException.BAD_VERSION,
        "Protocol version ${version} not supported"
    )
}

// Missing version
if (!hasVersion) {
    throw TProtocolException(
        TProtocolException.BAD_VERSION,
        "Missing version in protocol header"
    )
}
```

### NOT_IMPLEMENTED

```cangjie
// Unsupported type
throw TProtocolException(
    TProtocolException.NOT_IMPLEMENTED,
    "Type ${typeName} not implemented"
)

// Unsupported operation
throw TProtocolException(
    TProtocolException.NOT_IMPLEMENTED,
    "Operation not supported by this protocol"
)
```

### DEPTH_LIMIT

```cangjie
// Too deeply nested
if (depth > maxDepth) {
    throw TProtocolException(
        TProtocolException.DEPTH_LIMIT,
        "Nesting depth ${depth} exceeds limit ${maxDepth}"
    )
}
```

## Error Handling Pattern

```cangjie
public func safeRead(protocol: TProtocol): ?MyStruct {
    try {
        return MyStruct.read(protocol)
    } catch (e: TProtocolException) {
        match (e.getType()) {
            case TProtocolException.BAD_VERSION =>
                println("Client version incompatible")
                return None
            case TProtocolException.SIZE_LIMIT =>
                println("Message too large")
                return None
            case _ =>
                println("Protocol error: ${e.message}")
                throw e  // Re-throw for unexpected errors
        }
    }
}
```

## Protocol Implementation Example

```cangjie
public func readInt32(): Int32 {
    let data = transport.read(4)
    
    if (data.size < 4) {
        throw TProtocolException(
            TProtocolException.INVALID_DATA,
            "Insufficient bytes for Int32"
        )
    }
    
    // Parse and return
    (Int32(data[0]) << 24) | 
    (Int32(data[1]) << 16) | 
    (Int32(data[2]) << 8) | 
    Int32(data[3])
}

public func readString(): String {
    let length = readInt32()
    
    if (length < 0) {
        throw TProtocolException(
            TProtocolException.NEGATIVE_SIZE,
            "Negative string length: ${length}"
        )
    }
    
    if (length > maxStringLength) {
        throw TProtocolException(
            TProtocolException.SIZE_LIMIT,
            "String length ${length} exceeds limit"
        )
    }
    
    let data = transport.read(length)
    String.fromUtf8(data)
}
```

## Difference from TTransportException

- **TProtocolException**: Protocol-level errors (parsing, validation, data format)
- **TTransportException**: Transport-level errors (I/O, connectivity, timeouts)

```cangjie
// Protocol error - bad data format
throw TProtocolException(
    TProtocolException.INVALID_DATA,
    "Malformed JSON"
)

// Transport error - I/O failure
throw TTransportException(
    TTransportException.END_OF_FILE,
    "Connection closed"
)
```

## Notes

- Extends `TException` for consistent error hierarchy
- Type codes enable programmatic error handling
- All protocol implementations should use these exception types
- Helps distinguish between protocol and transport errors
- Type constants are consistent across all protocols
- Always include descriptive error messages
- Use appropriate type for specific error conditions
- Can be caught specifically or as general TException
- Thread-safe (exception objects are typically short-lived)

