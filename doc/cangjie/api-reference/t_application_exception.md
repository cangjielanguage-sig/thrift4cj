# TApplicationException

Application level exception for Thrift RPC errors. Represents various types of application-level errors that can occur during Thrift service processing, with specific error codes for different scenarios.

## Class Declaration

```cangjie
public class TApplicationException <: TException & TSerializable<TApplicationException>
```

## Constants

### Exception Type Constants

```cangjie
public static let UNKNOWN: Int32 = 0
public static let UNKNOWN_METHOD: Int32 = 1
public static let INVALID_MESSAGE_TYPE: Int32 = 2
public static let WRONG_METHOD_NAME: Int32 = 3
public static let BAD_SEQUENCE_ID: Int32 = 4
public static let MISSING_RESULT: Int32 = 5
public static let INTERNAL_ERROR: Int32 = 6
public static let PROTOCOL_ERROR: Int32 = 7
public static let INVALID_TRANSFORM: Int32 = 8
public static let INVALID_PROTOCOL: Int32 = 9
public static let UNSUPPORTED_CLIENT_TYPE: Int32 = 10
```

Predefined exception type codes for different error scenarios:
- `UNKNOWN` - unknown error type
- `UNKNOWN_METHOD` - method name not recognized by the service
- `INVALID_MESSAGE_TYPE` - invalid message type received
- `WRONG_METHOD_NAME` - method name doesn't match expected value
- `BAD_SEQUENCE_ID` - sequence ID mismatch
- `MISSING_RESULT` - expected result is missing
- `INTERNAL_ERROR` - internal server error
- `PROTOCOL_ERROR` - protocol-level error
- `INVALID_TRANSFORM` - invalid transformation
- `INVALID_PROTOCOL` - invalid protocol
- `UNSUPPORTED_CLIENT_TYPE` - client type not supported

## Constructors

### Default Constructor

```cangjie
public init()
```

Creates a default TApplicationException with UNKNOWN type.

### Type Constructor

```cangjie
public init(exceptionType: Int32)
```

Creates a TApplicationException with the specified exception type.

**Parameters:**
- `exceptionType: Int32` - the type of exception (e.g., UNKNOWN_METHOD, INTERNAL_ERROR)

### Type and Message Constructor

```cangjie
public init(exceptionType: Int32, message: String)
```

Creates a TApplicationException with type and message.

**Parameters:**
- `exceptionType: Int32` - the type of exception
- `message: String` - the error message

### Message Constructor

```cangjie
public init(message: String)
```

Creates a TApplicationException with just a message (UNKNOWN type).

**Parameters:**
- `message: String` - the error message

## Static Methods

### `thriftType(): TType`

Returns the Thrift type identifier for this exception.

**Returns:**
- `TType` - TType.STRUCT as exceptions are serialized as structs

### `read(proto: TProtocol): TApplicationException`

Reads a TApplicationException from the protocol.

**Parameters:**
- `proto: TProtocol` - the protocol to read from

**Returns:**
- `TApplicationException` - a new TApplicationException instance

**Throws:**
- `TException` - if there is an error reading from the protocol

### `readFrom(iprot: TProtocol): TApplicationException`

Convenience factory method for constructing a TApplicationException given a TProtocol input.

**Parameters:**
- `iprot: TProtocol` - protocol from which an instance of TApplicationException is read

**Returns:**
- `TApplicationException` - an instance of TApplicationException read from iprot

**Throws:**
- `TException` - if there is an error reading from iprot

## Instance Methods

### `getType(): Int32`

Gets the exception type code.

**Returns:**
- `Int32` - the exception type (one of the static constants)

### `write(proto: TProtocol): Unit`

Writes this exception to the protocol.

**Parameters:**
- `proto: TProtocol` - the protocol to write to

### `hashCode(): Int64`

Computes a hash code for this exception.

**Returns:**
- `Int64` - a hash code based on the exception type

