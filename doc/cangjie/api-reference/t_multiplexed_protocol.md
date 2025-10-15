# TMultiplexedProtocol

Protocol-independent decorator that allows a client to communicate with a multiplexing Thrift server. Prepends the service name to the function name for CALL and ONEWAY messages, enabling clients to communicate with servers that use TMultiplexedProcessor. Note: Not used by servers. On the server, use TMultiplexedProcessor.

## Class Declaration

```cangjie
public open class TMultiplexedProtocol <: TWrappedProtocol
```

## Properties

### `serviceName: String`

The service name to prepend to function names.

## Constructors

### Service Name Constructor

```cangjie
public init(concreteProtocol: TProtocol, serviceName: String)
```

Create a multiplexed protocol with a specific service name.

**Parameters:**
- `concreteProtocol: TProtocol` - the underlying protocol to wrap
- `serviceName: String` - the service name to prepend to function names

### Default Constructor

```cangjie
public init(concreteProtocol: TProtocol)
```

Create a multiplexed protocol without a service name.

**Parameters:**
- `concreteProtocol: TProtocol` - the underlying protocol to wrap

## Public Methods

### `writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit` (override)

Write message begin with service name prefix for CALL and ONEWAY messages.

**Parameters:**
- `name: String` - the function name
- `messageType: TMessageType` - the message type
- `sequenceID: Int32` - the sequence ID

**Behavior:**
- For CALL and ONEWAY: Prepends `serviceName:` to function name
- For other types: Passes through unchanged

## Usage Example

```cangjie
// Create transport and base protocol
let transport = TSocket("localhost", 9090)
let baseProtocol = TBinaryProtocol(transport)

// Wrap with multiplexed protocol for Calculator service
let calcProtocol = TMultiplexedProtocol(baseProtocol, "Calculator")
let calcClient = CalculatorClient(calcProtocol)

// Wrap with multiplexed protocol for Weather service
let weatherProtocol = TMultiplexedProtocol(baseProtocol, "Weather")
let weatherClient = WeatherClient(weatherProtocol)

// Open transport
transport.open()

// Make calls - service names are automatically prepended
// Sends "Calculator:add" to server
let sum = calcClient.add(10, 20)

// Sends "Weather:getTemperature" to server
let temp = weatherClient.getTemperature("Beijing")

// Close transport
transport.close()
```

## Multiple Services Example

```cangjie
// Single transport for multiple services
let transport = TSocket("localhost", 9090)
transport.open()

// Service 1: Calculator
let calcProtocol = TMultiplexedProtocol(
    TBinaryProtocol(transport),
    "Calculator"
)
let calcClient = CalculatorClient(calcProtocol)
let result1 = calcClient.multiply(5, 7)

// Service 2: Weather
let weatherProtocol = TMultiplexedProtocol(
    TBinaryProtocol(transport),
    "Weather"
)
let weatherClient = WeatherClient(weatherProtocol)
let result2 = weatherClient.getForecast("Shanghai")

// Service 3: User
let userProtocol = TMultiplexedProtocol(
    TBinaryProtocol(transport),
    "User"
)
let userClient = UserClient(userProtocol)
let result3 = userClient.getProfile(123)

transport.close()
```

## Message Name Transformation

### For CALL Messages

**Without multiplexing:**
```
Function: "add"
```

**With multiplexing:**
```
Function: "Calculator:add"
```

### For ONEWAY Messages

**Without multiplexing:**
```
Function: "logEvent"
```

**With multiplexing:**
```
Function: "Logger:logEvent"
```

### For REPLY and EXCEPTION Messages

No transformation applied - passed through unchanged. These are response messages and don't need service routing.

## Empty Service Name

When constructed without a service name or with empty string:
```cangjie
let protocol = TMultiplexedProtocol(baseProtocol)
// OR
let protocol = TMultiplexedProtocol(baseProtocol, "")
```

Function names are passed through unchanged. Useful for:
- Communicating with non-multiplexed services
- Default processors on multiplexed servers
- Backward compatibility

## Protocol Wrapping

TMultiplexedProtocol extends TWrappedProtocol, which means:
- All protocol operations delegate to wrapped protocol
- Only `writeMessageBegin()` is modified
- Read operations are unmodified
- Compatible with any underlying protocol (Binary, Compact, JSON, etc.)

## Client-Side Only

**Important:** TMultiplexedProtocol is **only used by clients**.

Server-side multiplexing uses:
- `TMultiplexedProcessor` - routes requests to service processors
- No special protocol wrapping needed on server

## Complete Client Example

```cangjie
import thrift4cj.*

// Define multiple service clients
main() {
    // Create transport
    let socket = TSocket("localhost", 9090)
    
    try {
        socket.open()
        
        // Create multiplexed clients
        let calcProtocol = TMultiplexedProtocol(
            TBinaryProtocol(socket),
            "Calculator"
        )
        let calculator = CalculatorClient(calcProtocol)
        
        let weatherProtocol = TMultiplexedProtocol(
            TBinaryProtocol(socket),
            "Weather"
        )
        let weather = WeatherClient(weatherProtocol)
        
        // Make calls
        println("5 + 3 = ${calculator.add(5, 3)}")
        println("Temperature: ${weather.getTemperature("Beijing")}°C")
        
    } catch (e: Exception) {
        println("Error: ${e.message}")
    } finally {
        socket.close()
    }
}
```

## Protocol Compatibility

Works with any Thrift protocol:

```cangjie
// Binary Protocol
let binaryMulti = TMultiplexedProtocol(
    TBinaryProtocol(transport),
    "MyService"
)

// Compact Protocol
let compactMulti = TMultiplexedProtocol(
    TCompactProtocol(transport),
    "MyService"
)

// JSON Protocol
let jsonMulti = TMultiplexedProtocol(
    TJSONProtocol(transport),
    "MyService"
)
```

## Benefits

- **Service Isolation**: Different services on same connection
- **Resource Efficiency**: Single connection for multiple services
- **Clean API**: Transparent to service client code
- **Backward Compatible**: Optional service name for legacy support
- **Protocol Agnostic**: Works with any underlying protocol

## Common Patterns

### One Transport, Multiple Services

```cangjie
let transport = TSocket(host, port)
transport.open()

// Reuse same transport for different services
let service1 = Service1Client(
    TMultiplexedProtocol(TBinaryProtocol(transport), "Service1")
)
let service2 = Service2Client(
    TMultiplexedProtocol(TBinaryProtocol(transport), "Service2")
)
```

### Factory Pattern

```cangjie
class ClientFactory {
    let transport: TTransport
    
    public init(host: String, port: Int32) {
        transport = TSocket(host, port)
        transport.open()
    }
    
    public func createCalculatorClient(): CalculatorClient {
        CalculatorClient(
            TMultiplexedProtocol(TBinaryProtocol(transport), "Calculator")
        )
    }
    
    public func createWeatherClient(): WeatherClient {
        WeatherClient(
            TMultiplexedProtocol(TBinaryProtocol(transport), "Weather")
        )
    }
}
```

## Notes

- Service names are case-sensitive
- Service name separator is `:` (colon)
- Only modifies CALL and ONEWAY messages
- REPLY and EXCEPTION pass through unchanged
- Empty service name means no prefix added
- Must match service names registered on server
- Client-side only (servers use TMultiplexedProcessor)
- Thread-safe if underlying protocol is thread-safe
- Open class allows for custom extensions

