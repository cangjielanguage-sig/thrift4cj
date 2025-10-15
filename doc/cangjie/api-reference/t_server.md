# TServer

Abstract server interface for Thrift servers. This interface defines the contract for server implementations, providing methods for starting, stopping, and managing server state.

## Interface Declaration

```cangjie
public interface TServer
```

## Methods

### `serve(): Unit`

The serve method fires up the server and gets things going. This is the main entry point for server operation.

### `stop(): Unit`

Stop the server. This is optional on a per-implementation basis. Not all servers are required to be cleanly stoppable.

### `isServing(): Bool`

Check if the server is currently serving.

**Returns:**
- `Bool` - true if the server is currently active and serving requests

### `getShouldStop(): Bool`

Check if the server should stop.

**Returns:**
- `Bool` - true if the server is scheduled to stop

### `setShouldStop(shouldStop: Bool): Unit`

Set whether the server should stop.

**Parameters:**
- `shouldStop: Bool` - true to signal the server to stop, false otherwise

## Purpose

TServer provides:
- Standard interface for all Thrift server implementations
- Lifecycle management (start, stop, status)
- Consistent API across different server types
- Control over server execution

## Common Implementations

- **TSimpleServer**: Single-threaded blocking server
- **TThreadPoolServer**: Multi-threaded server with thread pool
- **TNonblockingServer**: Asynchronous non-blocking server (if available)

## Usage Example

```cangjie
// Create server
let serverTransport = TServerSocket(9090)
let processor = MyServiceProcessor(MyServiceImpl())

let server: TServer = TSimpleServer(
    processor: processor,
    serverTransport: serverTransport,
    protocolFactory: { t => TBinaryProtocol(t) }
)

// Start serving (blocks)
server.serve()
```

## Notes

- Core interface for all Thrift servers
- serve() typically blocks until server stops
- stop() is optional (default implementation does nothing)
- Not all servers support clean shutdown
- State management via isServing() and setShouldStop()
- Implementations handle threading model

---

# ServerArgs

Server arguments structure that holds configuration for server creation. Instead of factories, this uses functions to create new instances. Provides a fluent API for configuring server components.

## Class Declaration

```cangjie
public class ServerArgs
```

## Properties

### `serverTransport: TServerTransport`

The server transport for accepting connections.

### `processor: (TTransport) -> TProcessor`

Function that creates a processor from a transport.

### `inputTransport: (TTransport) -> TTransport`

Function that creates an input transport from a base transport.

### `outputTransport: (TTransport) -> TTransport`

Function that creates an output transport from a base transport.

### `inputProtocol: (TTransport) -> TProtocol`

Function that creates an input protocol from a transport.

### `outputProtocol: (TTransport) -> TProtocol`

Function that creates an output protocol from a transport.

## Constructor

### `init(transport: TServerTransport)`

Creates a new ServerArgs with the specified server transport. Sets default values that throw errors if not configured properly.

**Parameters:**
- `transport: TServerTransport` - the server transport to use for accepting connections

**Throws:**
- `TApplicationException` - if no processor is configured (when used)
- `TProtocolException` - if no input protocol is configured (when used)

## Configuration Methods

All methods return `ServerArgs` for method chaining.

### `setProcessor(processorFunc: (TTransport) -> TProcessor): ServerArgs`

Set the processor function.

**Parameters:**
- `processorFunc: (TTransport) -> TProcessor` - function that creates a processor from a transport

### `setTransport(transportFunc: (TTransport) -> TTransport): ServerArgs`

Set the transport function for both input and output.

**Parameters:**
- `transportFunc: (TTransport) -> TTransport` - function that transforms a transport

### `setInputTransport(transportFunc: (TTransport) -> TTransport): ServerArgs`

Set the input transport function.

**Parameters:**
- `transportFunc: (TTransport) -> TTransport` - function that creates an input transport from a base transport

### `setOutputTransport(transportFunc: (TTransport) -> TTransport): ServerArgs`

Set the output transport function.

**Parameters:**
- `transportFunc: (TTransport) -> TTransport` - function that creates an output transport from a base transport

### `setProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs`

Set the protocol function for both input and output.

**Parameters:**
- `protocolFunc: (TTransport) -> TProtocol` - function that creates a protocol from a transport

### `setInputProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs`

Set the input protocol function.

**Parameters:**
- `protocolFunc: (TTransport) -> TProtocol` - function that creates an input protocol from a transport

### `setOutputProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs`

Set the output protocol function.

**Parameters:**
- `protocolFunc: (TTransport) -> TProtocol` - function that creates an output protocol from a transport

## Usage Examples

### Basic Configuration

```cangjie
let serverTransport = TServerSocket(9090)
let processor = MyServiceProcessor(MyServiceImpl())

let args = ServerArgs(serverTransport)
    .setProcessor({ _ => processor })
    .setProtocol({ transport => TBinaryProtocol(transport) })

// Use args to create server
let server = TSimpleServer(args)
server.serve()
```

### With Framed Transport

```cangjie
let args = ServerArgs(TServerSocket(9090))
    .setProcessor({ _ => MyServiceProcessor(MyServiceImpl()) })
    .setTransport({ transport => TFramedTransport(transport) })
    .setProtocol({ transport => TBinaryProtocol(transport) })

let server = TSimpleServer(args)
server.serve()
```

### Different Input/Output Protocols

```cangjie
let args = ServerArgs(TServerSocket(9090))
    .setProcessor({ _ => processor })
    .setInputProtocol({ t => TBinaryProtocol(t) })
    .setOutputProtocol({ t => TCompactProtocol(t) })

let server = TSimpleServer(args)
```

### With Buffered Transports

```cangjie
let args = ServerArgs(TServerSocket(9090))
    .setProcessor({ _ => processor })
    .setInputTransport({ t => TBufferedTransport(t, 4096) })
    .setOutputTransport({ t => TBufferedTransport(t, 4096) })
    .setProtocol({ t => TBinaryProtocol(t) })
```

### Per-Connection Processor

```cangjie
// Create different processor for each connection
let args = ServerArgs(TServerSocket(9090))
    .setProcessor({ transport =>
        // Could use transport info to customize
        MyServiceProcessor(MyServiceImpl())
    })
    .setProtocol({ t => TBinaryProtocol(t) })
```

### Complete Example

```cangjie
// Service implementation
class CalculatorImpl <: Calculator {
    public func add(a: Int32, b: Int32): Int32 {
        a + b
    }
}

// Server setup
let serverTransport = TServerSocket(9090)

let args = ServerArgs(serverTransport)
    .setProcessor({ _ => CalculatorProcessor(CalculatorImpl()) })
    .setTransport({ transport => TFramedTransport(transport) })
    .setProtocol({ transport => TBinaryProtocol(transport) })

// Create and start server
let server = TSimpleServer(args)
println("Starting server on port 9090...")
server.serve()
```

## Configuration Patterns

### Minimal Setup

```cangjie
let args = ServerArgs(serverTransport)
    .setProcessor({ _ => processor })
    .setProtocol({ t => TBinaryProtocol(t) })
// Uses identity transport (no transformation)
```

### Production Setup

```cangjie
let args = ServerArgs(TServerSocket(9090))
    .setProcessor({ _ => processor })
    .setTransport({ t => TFramedTransport(t, 16_384_000) })
    .setProtocol({ t => TBinaryProtocol(t) })
```

### Debug Setup

```cangjie
let args = ServerArgs(serverTransport)
    .setProcessor({ _ => LoggingProcessor(processor) })
    .setProtocol({ t => TJSONProtocol(t) })  // Human-readable
```

### Multiplexed Services

```cangjie
let multiProcessor = TMultiplexedProcessor()
multiProcessor.register(calcProcessor, "Calculator")
multiProcessor.register(weatherProcessor, "Weather")

let args = ServerArgs(serverTransport)
    .setProcessor({ _ => multiProcessor })
    .setProtocol({ t => TBinaryProtocol(t) })
```

## Function-Based Design

ServerArgs uses functions instead of factories:
- **Flexibility**: Create new instances per connection
- **Simplicity**: No need for factory classes
- **Context**: Access connection info in lambdas
- **Type Safety**: Compiler checks function signatures

```cangjie
// Function approach
.setProcessor({ transport => 
    MyProcessor(transport.getRemoteAddress())
})

// vs Factory approach (not used)
// .setProcessorFactory(new ProcessorFactory())
```

## Default Behavior

### Transport Functions
- Default: identity function (no transformation)
- `inputTransport`: passes through unchanged
- `outputTransport`: passes through unchanged

### Protocol Functions
- Default: throws exception
- Must be configured before use
- Prevents accidental misconfiguration

### Processor Function
- Default: throws exception
- Must be configured before use
- Core requirement for server operation

## Error Handling

```cangjie
// Missing processor
let args = ServerArgs(serverTransport)
    .setProtocol({ t => TBinaryProtocol(t) })
// Will throw TApplicationException when processor is called

// Missing protocol
let args = ServerArgs(serverTransport)
    .setProcessor({ _ => processor })
// Will throw TProtocolException when protocol is created

// Proper configuration
let args = ServerArgs(serverTransport)
    .setProcessor({ _ => processor })
    .setProtocol({ t => TBinaryProtocol(t) })
// Will work correctly
```

## Transport/Protocol Layering

```cangjie
// Transport stack: Socket -> Framed -> Buffered
let args = ServerArgs(serverTransport)
    .setTransport({ socket =>
        let framed = TFramedTransport(socket)
        TBufferedTransport(framed, 8192)
    })
    .setProtocol({ transport => TBinaryProtocol(transport) })

// Protocol wraps the transport stack
// Client -> Protocol -> Buffered -> Framed -> Socket
```

## Best Practices

1. **Always configure processor and protocol** - required for operation
2. **Use setTransport() for symmetric cases** - same transform for input/output
3. **Use setProtocol() for symmetric cases** - same protocol for both
4. **Add framing for production** - prevents message fragmentation issues
5. **Use binary protocol for performance** - fastest serialization
6. **Consider buffering for throughput** - reduces system calls
7. **Keep lambdas simple** - complex logic belongs elsewhere
8. **Validate configuration** - ensure all required components set

## Thread Safety

- ServerArgs is not thread-safe during configuration
- Should be fully configured before passing to server
- Each connection gets independent instances via functions
- Functions must create thread-safe instances

## Performance Considerations

- Functions called per connection (not per request)
- Keep function execution fast
- Avoid allocations in hot paths
- Reuse processors when possible
- Consider connection pooling for transports

## Notes

- Uses Builder pattern with method chaining
- Functions provide per-connection customization
- Default transports are identity functions
- Default protocols throw exceptions (must configure)
- Processor function typically returns singleton
- Transport/protocol functions create new instances
- Supports asymmetric input/output configuration
- Essential configuration object for all servers
- Type-safe function signatures
- Errors caught at configuration time where possible

