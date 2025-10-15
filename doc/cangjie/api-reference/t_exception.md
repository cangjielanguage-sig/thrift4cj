# TException

Base exception class for Thrift operations. This class serves as the base exception for all Thrift-related errors. It extends the standard Exception class and provides constructors for both parameterless and message-based exception creation.

## Class Declaration

```cangjie
public open class TException <: Exception
```

## Constructors

### Default Constructor

```cangjie
public init()
```

Creates a new TException without a message.

### Message Constructor

```cangjie
public init(message: String)
```

Creates a new TException with a message.

**Parameters:**
- `message: String` - the error message describing the exception

## Usage Example

```cangjie
// Throw a TException with a message
throw TException("Connection failed")

// Throw a TException without a message
throw TException()

// Catch TException
try {
    // Thrift operation
} catch (e: TException) {
    println("Thrift error: ${e.message}")
}
```

## Subclasses

TException is the base class for more specific Thrift exceptions:
- `TApplicationException` - application-level RPC errors
- `TProtocolException` - protocol-level errors
- `TTransportException` - transport-level errors

## Notes

- This is an `open` class, allowing for extension by custom exception types
- All Thrift-specific exceptions should extend TException for consistent error handling
- The class inherits all properties and methods from the standard `Exception` class
- Use specific exception subclasses when possible for better error classification

