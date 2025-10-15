# TMultiplexedProcessor

TMultiplexedProcessor allows a single server to provide multiple services. Dispatches to a service-specific processor based on the `Service:Function` name embedded in the message name for CALL and ONEWAY messages. This enables a single Thrift server to handle multiple services by routing requests based on the service name prefix in the message name.

## Class Declaration

```cangjie
public class TMultiplexedProcessor <: TProcessor
```

## Constructor

```cangjie
public init(defaultProcessor: ?TProcessor = None)
```

Create a multiplexed processor with an optional default processor.

**Parameters:**
- `defaultProcessor: ?TProcessor` - optional default processor to use when no service-specific processor is found

## Public Methods

### `registerDefault(processor: TProcessor): Unit`

Register a default processor for handling requests without service prefix.

**Parameters:**
- `processor: TProcessor` - the processor to use as default

### `register(processor: TProcessor, service: String): Unit`

Register a processor for a specific service.

**Parameters:**
- `processor: TProcessor` - the processor to handle requests for the service
- `service: String` - the service name to register the processor for

### `process(inProtocol: TProtocol, outProtocol: TProtocol): Unit`

Process a Thrift message by routing it to the appropriate service processor.

**Parameters:**
- `inProtocol: TProtocol` - input protocol for reading the message
- `outProtocol: TProtocol` - output protocol for writing the response

**Throws:**
- `TException` - if the message type is incompatible or if no processor is found

## Usage Example

```cangjie
// Define service implementations
class CalculatorImpl <: Calculator { /* ... */ }
class WeatherImpl <: Weather { /* ... */ }

// Create service processors
let calcProcessor = CalculatorProcessor(CalculatorImpl())
let weatherProcessor = WeatherProcessor(WeatherImpl())

// Create multiplexed processor
let multiProcessor = TMultiplexedProcessor()

// Register services with names
multiProcessor.register(calcProcessor, "Calculator")
multiProcessor.register(weatherProcessor, "Weather")

// Optionally register default processor
let defaultProcessor = SomeDefaultProcessor()
multiProcessor.registerDefault(defaultProcessor)

// Use with server
let server = TSimpleServer(
    processor: multiProcessor,
    serverTransport: serverTransport,
    protocolFactory: { transport => TBinaryProtocol(transport) }
)

server.serve()
```

## Client Usage

Clients must use `TMultiplexedProtocol` to add service prefix:

```cangjie
import thrift4cj.*

// Create transport and protocol
let transport = TSocket("localhost", 9090)
let protocol = TBinaryProtocol(transport)

// Wrap with multiplexed protocol specifying service name
let calcProtocol = TMultiplexedProtocol(protocol, "Calculator")
let calcClient = CalculatorClient(calcProtocol)

let weatherProtocol = TMultiplexedProtocol(protocol, "Weather")
let weatherClient = WeatherClient(weatherProtocol)

// Make calls
transport.open()
let sum = calcClient.add(1, 2)
let temp = weatherClient.getTemperature("Beijing")
transport.close()
```

## Message Name Format

### With Service Prefix
```
Service:Function
```

Example: `Calculator:add`, `Weather:getTemperature`

### Without Service Prefix
```
Function
```

Uses default processor if registered.

## Routing Logic

1. **Read message header** from input protocol
2. **Validate message type** (must be CALL or ONEWAY)
3. **Parse message name** for service prefix:
   - If contains `:` separator → extract service name and function name
   - If no `:` separator → use default processor
4. **Find processor**:
   - Look up service-specific processor by service name
   - Or use default processor if no prefix
5. **Delegate to processor** with rewritten message name (function only)

## Message Type Restrictions

Only processes:
- **CALL** (1): Standard RPC requests
- **ONEWAY** (4): One-way messages

Rejects:
- **REPLY** (2): Not valid for server-side processing
- **EXCEPTION** (3): Not valid for server-side processing

## Error Conditions

### Missing Processor
```
TException: Missing processor for service 'ServiceName'
```
Thrown when service-specific processor not registered.

### Missing Default
```
TException: Missing default processor
```
Thrown when no service prefix and no default processor registered.

### Incompatible Message Type
```
TException: Incompatible message type
```
Thrown when message type is REPLY or EXCEPTION.

---

# StoredMessage

A protocol wrapper that returns a pre-stored message tuple on readMessageBegin. This class delegates all other behavior to the wrapped protocol instance while providing a pre-stored message tuple for readMessageBegin calls. Used internally by TMultiplexedProcessor to route messages to specific service processors.

## Class Declaration

```cangjie
class StoredMessage <: TWrappedProtocol
```

## Constructor

```cangjie
init(message: (String, TMessageType, Int32), proto: TProtocol)
```

Create a StoredMessage wrapper with a pre-stored message tuple.

**Parameters:**
- `message: (String, TMessageType, Int32)` - the pre-stored message tuple (name, type, sequenceID)
- `proto: TProtocol` - the protocol to wrap and delegate other operations to

## Public Methods

### `readMessageBegin(): (String, TMessageType, Int32)`

Return the pre-stored message tuple instead of reading from protocol.

**Returns:**
- `(String, TMessageType, Int32)` - the pre-stored message tuple (name, type, sequenceID)

## Purpose

StoredMessage is used internally to:
1. Intercept `readMessageBegin()` calls
2. Return modified message name (without service prefix)
3. Delegate all other protocol operations to wrapped protocol

This allows processors to receive function names without service prefixes while maintaining the original protocol stream position.

## Complete Server Example

```cangjie
import thrift4cj.*
import std.net.*

// Service implementations
class CalculatorImpl <: Calculator {
    public func add(a: Int32, b: Int32): Int32 {
        a + b
    }
    
    public func multiply(a: Int32, b: Int32): Int32 {
        a * b
    }
}

class WeatherImpl <: Weather {
    public func getTemperature(city: String): Float64 {
        // Return temperature for city
        25.5
    }
}

// Create processors
let calcProcessor = CalculatorProcessor(CalculatorImpl())
let weatherProcessor = WeatherProcessor(WeatherImpl())

// Create multiplexed processor
let multiProcessor = TMultiplexedProcessor()
multiProcessor.register(calcProcessor, "Calculator")
multiProcessor.register(weatherProcessor, "Weather")

// Create server transport
let serverSocket = TcpServerSocket()
serverSocket.bind(SocketAddress.inet(InetAddress.any(), 9090))
serverSocket.listen(128)

let serverTransport = TServerSocketTransport(serverSocket)

// Create server
let server = TSimpleServer(
    processor: multiProcessor,
    serverTransport: serverTransport,
    protocolFactory: { transport => TBinaryProtocol(transport) }
)

println("Multiplexed server listening on port 9090")
println("Services: Calculator, Weather")
server.serve()
```

## Benefits

- **Single Port**: Multiple services on one port
- **Resource Efficiency**: One server for multiple services
- **Backward Compatible**: Optional default processor for non-multiplexed clients
- **Clean Separation**: Services remain independent
- **Easy Maintenance**: Add/remove services without changing infrastructure

## Notes

- Service names are case-sensitive
- Service name separator is `:` (colon)
- Only CALL and ONEWAY messages are multiplexed
- REPLY and EXCEPTION are not processed (they're responses, not requests)
- Default processor handles messages without service prefix
- StoredMessage is an internal implementation detail
- Compatible with all Thrift protocols
- Thread-safe if underlying processors are thread-safe

