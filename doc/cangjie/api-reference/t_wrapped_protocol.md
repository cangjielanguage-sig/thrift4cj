# TWrappedProtocol

Generic wrapper that implements TProtocol by delegating to a concrete protocol instance. Useful for subclassing protocols and overriding selected methods. Provides a decorator pattern implementation that allows extending existing protocol functionality without modifying the original implementation.

## Class Declaration

```cangjie
public open class TWrappedProtocol <: TProtocol
```

## Constructor

### `init(concreteProtocol: TProtocol)`

Create a wrapper around an existing concrete TProtocol implementation.

**Parameters:**
- `concreteProtocol: TProtocol` - the concrete protocol instance to wrap

## Purpose

TWrappedProtocol provides:
- Decorator pattern for protocols
- Ability to override specific methods
- Protocol composition and chaining
- Cross-cutting concerns (logging, metrics, validation)
- Protocol transformation without modification

## Key Features

- **Open class**: Can be extended to customize behavior
- **Full delegation**: All methods delegate to wrapped protocol
- **Selective override**: Only override methods you need to change
- **Transparent wrapping**: Works with any TProtocol implementation
- **Open methods**: `readMessageBegin()` and `writeMessageBegin()` are open for override

## All Methods

All methods delegate to the wrapped `concreteProtocol`. See `TProtocol` documentation for detailed method descriptions.

### Transport Access
- `getTransport(): TTransport`

### Read Methods (29 methods)
- Message operations: `readMessageBegin()`, `readMessageEnd()`, `readMessageType()`
- Struct operations: `readStructBegin()`, `readStructEnd()`
- Field operations: `readFieldBegin()`, `readFieldEnd()`
- Collection operations: `readMapBegin()`, `readMapEnd()`, `readSetBegin()`, `readSetEnd()`, `readListBegin()`, `readListEnd()`
- Basic types: `readBool()`, `readByte()`, `readInt16()`, `readInt32()`, `readInt64()`, `readFloat64()`, `readString()`, `readBinary()`, `readUuid()`

### Write Methods (28 methods)
- Message operations: `writeMessageBegin()`, `writeMessageEnd()`
- Struct operations: `writeStructBegin()`, `writeStructEnd()`
- Field operations: `writeFieldBegin()`, `writeFieldStop()`, `writeFieldEnd()`
- Collection operations: `writeMapBegin()`, `writeMapEnd()`, `writeSetBegin()`, `writeSetEnd()`, `writeListBegin()`, `writeListEnd()`
- Basic types: `writeBool()`, `writeByte()`, `writeInt16()`, `writeInt32()`, `writeInt64()`, `writeFloat64()`, `writeString()`, `writeBinary()`, `writeUuid()`

### Utility Methods
- `getMinSerializedSize(dataType: TType): Int32`

## Usage Examples

### Basic Wrapping

```cangjie
// Wrap an existing protocol
let baseProtocol = TBinaryProtocol(transport)
let wrappedProtocol = TWrappedProtocol(baseProtocol)

// Use wrapped protocol transparently
wrappedProtocol.writeInt32(42)
let value = wrappedProtocol.readInt32()
```

### Logging Protocol

```cangjie
public class LoggingProtocol <: TWrappedProtocol {
    private let logger: Logger
    
    public init(protocol: TProtocol, logger: Logger) {
        super(protocol)
        this.logger = logger
    }
    
    public override func readMessageBegin(): (String, TMessageType, Int32) {
        let (name, msgType, seqId) = super.readMessageBegin()
        logger.info("Read message: ${name}, type: ${msgType}, seqId: ${seqId}")
        return (name, msgType, seqId)
    }
    
    public override func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        logger.info("Write message: ${name}, type: ${messageType}, seqId: ${sequenceID}")
        super.writeMessageBegin(name, messageType, sequenceID)
    }
}

// Usage
let baseProtocol = TBinaryProtocol(transport)
let loggingProtocol = LoggingProtocol(baseProtocol, logger)

// All operations are logged
loggingProtocol.writeMessageBegin("myMethod", TMessageType.CALL, 1)
```

### Metrics Protocol

```cangjie
public class MetricsProtocol <: TWrappedProtocol {
    private var messageCount: Int64 = 0
    private var bytesRead: Int64 = 0
    private var bytesWritten: Int64 = 0
    
    public init(protocol: TProtocol) {
        super(protocol)
    }
    
    public override func readMessageBegin(): (String, TMessageType, Int32) {
        messageCount++
        return super.readMessageBegin()
    }
    
    public override func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        messageCount++
        super.writeMessageBegin(name, messageType, sequenceID)
    }
    
    public func getMessageCount(): Int64 {
        messageCount
    }
    
    public func resetMetrics(): Unit {
        messageCount = 0
        bytesRead = 0
        bytesWritten = 0
    }
}

// Usage
let metricsProtocol = MetricsProtocol(TBinaryProtocol(transport))

// Make calls
client.someMethod()
client.anotherMethod()

// Check metrics
println("Messages processed: ${metricsProtocol.getMessageCount()}")
```

### Validation Protocol

```cangjie
public class ValidationProtocol <: TWrappedProtocol {
    public init(protocol: TProtocol) {
        super(protocol)
    }
    
    public override func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        if (name.isEmpty()) {
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "Message name cannot be empty"
            )
        }
        if (sequenceID < 0) {
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "Sequence ID must be non-negative"
            )
        }
        super.writeMessageBegin(name, messageType, sequenceID)
    }
}
```

### Timing Protocol

```cangjie
public class TimingProtocol <: TWrappedProtocol {
    private var startTime: Int64 = 0
    
    public init(protocol: TProtocol) {
        super(protocol)
    }
    
    public override func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        startTime = System.currentTimeMillis()
        super.writeMessageBegin(name, messageType, sequenceID)
    }
    
    public override func readMessageBegin(): (String, TMessageType, Int32) {
        let result = super.readMessageBegin()
        let elapsed = System.currentTimeMillis() - startTime
        println("RPC call took ${elapsed}ms")
        return result
    }
}
```

### Compression Protocol Wrapper

```cangjie
public class CompressionProtocol <: TWrappedProtocol {
    private let compressor: Compressor
    
    public init(protocol: TProtocol, compressor: Compressor) {
        super(protocol)
        this.compressor = compressor
    }
    
    public override func writeString(value: String): Unit {
        // Compress large strings
        if (value.size > 1024) {
            let compressed = compressor.compress(value.toUtf8())
            super.writeBinary(compressed)
        } else {
            super.writeString(value)
        }
    }
    
    public override func readString(): String {
        let data = super.readBinary()
        // Decompress if needed
        if (isCompressed(data)) {
            let decompressed = compressor.decompress(data)
            return String.fromUtf8(decompressed)
        }
        return String.fromUtf8(data)
    }
}
```

## Layering Multiple Wrappers

```cangjie
// Base protocol
let baseProtocol = TBinaryProtocol(transport)

// Add logging
let loggingProtocol = LoggingProtocol(baseProtocol, logger)

// Add metrics
let metricsProtocol = MetricsProtocol(loggingProtocol)

// Add validation
let validationProtocol = ValidationProtocol(metricsProtocol)

// Use fully wrapped protocol
let client = MyServiceClient(validationProtocol)

// Execution order:
// Client -> Validation -> Metrics -> Logging -> Binary -> Transport
```

## Common Patterns

### Debug Protocol

```cangjie
public class DebugProtocol <: TWrappedProtocol {
    private let debug: Bool
    
    public init(protocol: TProtocol, debug: Bool = true) {
        super(protocol)
        this.debug = debug
    }
    
    public override func writeInt32(value: Int32): Unit {
        if (debug) {
            println("Writing Int32: ${value}")
        }
        super.writeInt32(value)
    }
    
    public override func readInt32(): Int32 {
        let value = super.readInt32()
        if (debug) {
            println("Read Int32: ${value}")
        }
        return value
    }
}
```

### Protocol Adapter

```cangjie
// Adapt between different protocol versions
public class ProtocolV1ToV2Adapter <: TWrappedProtocol {
    public init(v1Protocol: TProtocol) {
        super(v1Protocol)
    }
    
    public override func readMessageBegin(): (String, TMessageType, Int32) {
        // Read v1 format
        let (name, msgType, seqId) = super.readMessageBegin()
        
        // Transform to v2 format (example)
        let v2Name = transformName(name)
        return (v2Name, msgType, seqId)
    }
    
    private func transformName(v1Name: String): String {
        // Version-specific transformation
        v1Name.replace("old_", "new_")
    }
}
```

### Error Handling Protocol

```cangjie
public class ErrorHandlingProtocol <: TWrappedProtocol {
    private let errorHandler: (Exception) -> Unit
    
    public init(protocol: TProtocol, errorHandler: (Exception) -> Unit) {
        super(protocol)
        this.errorHandler = errorHandler
    }
    
    public override func readMessageBegin(): (String, TMessageType, Int32) {
        try {
            return super.readMessageBegin()
        } catch (e: Exception) {
            errorHandler(e)
            throw e
        }
    }
    
    public override func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        try {
            super.writeMessageBegin(name, messageType, sequenceID)
        } catch (e: Exception) {
            errorHandler(e)
            throw e
        }
    }
}
```

## Advantages

1. **Non-invasive**: Extends functionality without modifying original
2. **Composable**: Stack multiple wrappers
3. **Selective**: Override only what you need
4. **Transparent**: Works with existing code
5. **Reusable**: Apply to any protocol
6. **Testable**: Easy to test wrapped behavior

## Comparison with TMultiplexedProtocol

```cangjie
// TWrappedProtocol: Generic wrapper for any purpose
public class MyWrapper <: TWrappedProtocol {
    // Override any methods
}

// TMultiplexedProtocol: Specific wrapper for multiplexing
public class TMultiplexedProtocol <: TWrappedProtocol {
    // Specifically prepends service name
}
```

## Best Practices

1. **Override selectively**: Only override methods you need to change
2. **Call super**: Always call super methods unless replacing entirely
3. **Document behavior**: Explain what your wrapper does
4. **Keep it focused**: One wrapper per concern
5. **Chain wrappers**: Compose multiple wrappers for complex behavior
6. **Test thoroughly**: Verify wrapper doesn't break protocol semantics
7. **Handle errors**: Properly propagate exceptions
8. **Consider performance**: Wrapping adds overhead

## Testing

```cangjie
@Test
func testWrappedProtocol() {
    // Create test transport
    let transport = TMemoryBufferTransport()
    let baseProtocol = TBinaryProtocol(transport)
    
    // Wrap it
    let wrapped = TWrappedProtocol(baseProtocol)
    
    // Write through wrapper
    wrapped.writeInt32(42)
    wrapped.writeString("test")
    
    // Read through wrapper
    let i = wrapped.readInt32()
    let s = wrapped.readString()
    
    // Verify
    assert(i == 42)
    assert(s == "test")
}

@Test
func testLoggingProtocol() {
    let logs = ArrayList<String>()
    let logger = TestLogger({ msg => logs.append(msg) })
    
    let protocol = LoggingProtocol(TBinaryProtocol(transport), logger)
    
    protocol.writeMessageBegin("test", TMessageType.CALL, 1)
    
    assert(logs.size > 0)
    assert(logs[0].contains("test"))
}
```

## Performance Considerations

- Each wrapper adds overhead (method call)
- Deep wrapper chains increase latency
- Consider flattening for production
- Profile to measure impact
- Disable wrappers (debug, logging) in production if needed

## Thread Safety

- TWrappedProtocol itself is not thread-safe
- Thread safety depends on wrapped protocol
- Don't share across threads
- Create separate instances per thread

## Notes

- Open class (can be extended)
- Implements full TProtocol interface
- All methods delegate to wrapped protocol
- Two methods are open for override: `readMessageBegin()`, `writeMessageBegin()`
- Other methods are not open but can be overridden in subclass
- Used by TMultiplexedProtocol
- Implements Decorator pattern
- Transparent to client code
- Can wrap any TProtocol implementation
- Supports arbitrary depth wrapping
- No performance overhead if not overridden
- Essential for protocol composition
- Enables cross-cutting concerns
- Foundation for protocol middleware

