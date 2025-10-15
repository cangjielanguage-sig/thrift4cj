# TSimpleServer

Simple server implementation that handles one client at a time. This server accepts connections, processes requests, and handles errors gracefully. Uses a single-threaded approach with spawned tasks for each client connection.

## Class Declaration

```cangjie
public class TSimpleServer <: TServer
```

## Constructor

### `init(args: ServerArgs)`

Creates a new TSimpleServer with the specified configuration.

**Parameters:**
- `args: ServerArgs` - server configuration including transport, processor, and protocol factories

## Methods

### `serve(): Unit`

Start the server and begin accepting client connections. Runs in a loop accepting connections and spawning tasks to handle each client. Each client is processed independently in its own task.

### `stop(): Unit`

Stop the server and interrupt the server transport. Sets the stopped flag and interrupts the server transport to break out of the accept loop.

### `isServing(): Bool`

Check if the server is currently serving.

**Returns:**
- `Bool` - true if the server is actively serving requests

### `getShouldStop(): Bool`

Check if the server should stop.

**Returns:**
- `Bool` - true if the server is scheduled to stop

### `setShouldStop(shouldStop: Bool): Unit`

Set whether the server should stop.

**Parameters:**
- `shouldStop: Bool` - true to signal the server to stop, false otherwise

## Architecture

TSimpleServer uses a concurrent task model:
1. Main thread listens for connections
2. Each accepted connection spawns a new task
3. Each task processes requests until client disconnects
4. Errors are logged but don't stop the server

## Usage Examples

### Basic Server

```cangjie
// Create server transport
let serverTransport = TServerSocket(9090)

// Configure server
let args = ServerArgs(serverTransport)
    .setProcessor({ _ => MyServiceProcessor(MyServiceImpl()) })
    .setProtocol({ transport => TBinaryProtocol(transport) })

// Create and start server
let server = TSimpleServer(args)
println("Starting server on port 9090...")
server.serve()  // Blocks until stopped
```

### With Framed Transport

```cangjie
let serverTransport = TServerSocket(9090)

let args = ServerArgs(serverTransport)
    .setProcessor({ _ => processor })
    .setTransport({ transport => TFramedTransport(transport) })
    .setProtocol({ transport => TBinaryProtocol(transport) })

let server = TSimpleServer(args)
server.serve()
```

### With Graceful Shutdown

```cangjie
let server = TSimpleServer(args)

// Start server in background
spawn {
    server.serve()
}

// Wait for server to be ready
while (!server.isServing()) {
    Thread.sleep(10)
}

println("Server is running")

// Later: graceful shutdown
server.stop()

// Wait for server to stop
while (server.isServing()) {
    Thread.sleep(10)
}

println("Server stopped")
```

### Complete Example

```cangjie
// Service implementation
class CalculatorImpl <: Calculator {
    public func add(a: Int32, b: Int32): Int32 {
        println("add(${a}, ${b})")
        return a + b
    }
    
    public func subtract(a: Int32, b: Int32): Int32 {
        println("subtract(${a}, ${b})")
        return a - b
    }
}

// Server setup
main() {
    try {
        // Create server transport
        let serverTransport = TServerSocket(9090)
        
        // Configure server
        let args = ServerArgs(serverTransport)
            .setProcessor({ _ => CalculatorProcessor(CalculatorImpl()) })
            .setTransport({ t => TFramedTransport(t) })
            .setProtocol({ t => TBinaryProtocol(t) })
        
        // Create and start server
        let server = TSimpleServer(args)
        println("Starting Calculator server on port 9090...")
        server.serve()
    } catch (e: Exception) {
        println("Server error: ${e.message}")
    }
}
```

### With Signal Handling

```cangjie
let server = TSimpleServer(args)

// Setup signal handler for graceful shutdown
SignalHandler.register(Signal.SIGINT, {
    println("Shutting down server...")
    server.stop()
})

println("Server starting (Ctrl+C to stop)...")
server.serve()
println("Server stopped")
```

### Multiple Services with Multiplexing

```cangjie
// Setup multiplexed processor
let multiProcessor = TMultiplexedProcessor()
multiProcessor.register(CalculatorProcessor(CalculatorImpl()), "Calculator")
multiProcessor.register(WeatherProcessor(WeatherImpl()), "Weather")

let args = ServerArgs(TServerSocket(9090))
    .setProcessor({ _ => multiProcessor })
    .setProtocol({ t => TBinaryProtocol(t) })

let server = TSimpleServer(args)
server.serve()
```

## Server Lifecycle

```cangjie
// 1. Create server
let server = TSimpleServer(args)
println(server.isServing())  // false

// 2. Start serving
spawn { server.serve() }

// 3. Wait for ready
while (!server.isServing()) {
    Thread.sleep(10)
}
println(server.isServing())  // true

// 4. Server is running
// ... server processes requests ...

// 5. Stop server
server.stop()

// 6. Wait for shutdown
while (server.isServing()) {
    Thread.sleep(10)
}
println(server.isServing())  // false
```

## Request Processing Flow

```cangjie
// For each accepted connection:

// 1. Accept connection
let client = serverTransport.accept()

// 2. Spawn task for this client
spawn {
    // 3. Create transports (with try-resource)
    try (input = args.inputTransport(client), 
         output = args.outputTransport(client)) {
        
        // 4. Create processor
        let processor = args.processor(client)
        
        // 5. Create protocols
        let inputProtocol = args.inputProtocol(input)
        let outputProtocol = args.outputProtocol(output)
        
        // 6. Process requests in loop
        while (true) {
            processor.process(inputProtocol, outputProtocol)
        }
    } catch (e: TException) {
        // Client disconnected or error
        // Task exits, resources cleaned up
    }
}
```

## Error Handling

### Client Errors

```cangjie
// Client errors are logged but don't stop server
try {
    processor.process(inputProtocol, outputProtocol)
} catch (e: TException) {
    // Client died, just move on
    LOGGER.debug("Client transportation exception: ${e.message}")
    // Task exits, next client can be accepted
}
```

### Accept Errors

```cangjie
try {
    let client = serverTransport.accept()
    // Process client...
} catch (e: TTransportException) {
    LOGGER.debug("Client transportation exception: ${e.message}")
    // Continue accepting other clients
}
```

### Processing Errors

```cangjie
catch (e: TException) {
    if (!stopped) {
        LOGGER.error("Thrift error occurred during processing: ${e.message}")
    }
} catch (e: Exception) {
    if (!stopped) {
        LOGGER.error("Error occurred during processing: ${e.message}")
    }
}
```

## Comparison with Other Servers

### TSimpleServer
- Single-threaded accept loop
- One task per connection
- Simple and easy to use
- Good for moderate loads
- No thread pool management

### TThreadPoolServer (if available)
- Thread pool for request handling
- Better for high loads
- More resource efficient
- More complex configuration

### TNonblockingServer (if available)
- Async I/O
- Very high concurrency
- Most complex
- Best for high-performance scenarios

## Performance Characteristics

- **Concurrency**: One task per connection
- **Throughput**: Moderate (limited by task overhead)
- **Resource Usage**: One task per active connection
- **Latency**: Low (no queuing)
- **Scalability**: Limited by number of tasks

## Concurrency Model

```cangjie
// Main thread:
while (!stopped) {
    accept()    // Block waiting for connection
    spawn {     // Spawn task for client
        process()
    }
}

// Task per client:
while (true) {
    read_request()
    process()
    write_response()
}
```

## Best Practices

1. **Use framed transport** for production
2. **Set socket timeouts** to prevent hung connections
3. **Monitor task count** to detect resource leaks
4. **Implement proper stop()** for graceful shutdown
5. **Log errors appropriately** (debug vs error)
6. **Use try-resource** for automatic cleanup
7. **Handle all exceptions** to keep server running
8. **Test shutdown sequence** thoroughly

## Thread Safety

- Server state is protected internally
- `stop()` can be called from any thread
- `serve()` should be called from single thread
- Multiple concurrent calls to `serve()` not supported

## Resource Management

```cangjie
// Automatic cleanup with try-resource
try (input = args.inputTransport(client), 
     output = args.outputTransport(client)) {
    // Process requests
    // Resources automatically closed on exit
}
```

## Logging

Uses `stdx.log.Logger` for structured logging:
- **Debug**: Client connection/disconnection events
- **Error**: Server processing errors

```cangjie
// Enable debug logging to see client events
LogConfig.setLevel("DEBUG")

// Server will log:
// - Client transportation exceptions (debug)
// - Thrift processing errors (error)
// - General processing errors (error)
```

## Common Patterns

### Health Check Server

```cangjie
spawn {
    let healthServer = TSimpleServer(
        ServerArgs(TServerSocket(9091))
            .setProcessor({ _ => HealthCheckProcessor() })
            .setProtocol({ t => TBinaryProtocol(t) })
    )
    healthServer.serve()
}

// Main server on 9090
let mainServer = TSimpleServer(mainArgs)
mainServer.serve()
```

### Auto-Restart on Error

```cangjie
while (true) {
    try {
        let server = TSimpleServer(args)
        server.serve()
    } catch (e: Exception) {
        println("Server crashed: ${e.message}")
        println("Restarting in 5 seconds...")
        Thread.sleep(5000)
    }
}
```

### Metrics Collection

```cangjie
class MetricsProcessor <: TProcessor {
    private let wrapped: TProcessor
    private var requestCount: Int64 = 0
    
    public init(wrapped: TProcessor) {
        this.wrapped = wrapped
    }
    
    public func process(input: TProtocol, output: TProtocol): Unit {
        requestCount++
        let start = System.currentTimeMillis()
        
        try {
            wrapped.process(input, output)
        } finally {
            let duration = System.currentTimeMillis() - start
            println("Request ${requestCount}: ${duration}ms")
        }
    }
}

let args = ServerArgs(serverTransport)
    .setProcessor({ _ => MetricsProcessor(actualProcessor) })
    .setProtocol({ t => TBinaryProtocol(t) })
```

## Testing

```cangjie
// Test server lifecycle
@Test
func testServerLifecycle() {
    let server = TSimpleServer(args)
    
    // Initially not serving
    assert(!server.isServing())
    
    // Start server
    spawn { server.serve() }
    
    // Wait for ready
    while (!server.isServing()) {
        Thread.sleep(10)
    }
    assert(server.isServing())
    
    // Stop server
    server.stop()
    
    // Wait for stopped
    while (server.isServing()) {
        Thread.sleep(10)
    }
    assert(!server.isServing())
}
```

## Limitations

1. **Not thread-pool based**: One task per connection
2. **No request queuing**: Requests processed immediately
3. **Limited concurrency control**: No max connection limit
4. **Basic error handling**: Errors logged but minimal retry logic
5. **No built-in metrics**: Must implement separately

## When to Use

**Good for:**
- Development and testing
- Small to medium traffic
- Simple deployments
- When simplicity is priority

**Not ideal for:**
- High-throughput applications
- Resource-constrained environments
- Need for fine-grained concurrency control
- Complex load balancing requirements

## Notes

- Implements TServer interface
- Each client runs in separate task
- Main thread blocks in serve()
- stop() interrupts accept loop
- Errors don't stop server
- Automatic resource cleanup
- Logs via global logger
- Single-threaded accept, multi-task processing
- Tasks run until client disconnects
- Graceful degradation on errors
- Simple and reliable for typical use cases

