# TBaseProcessor

Base processor implementation that handles message routing to appropriate process functions. This class provides the core logic for processing Thrift messages and delegating them to the appropriate handler methods.

## Class Declaration

```cangjie
public open class TBaseProcessor<INTERFACE> <: TProcessor
```

**Type Parameters:**
- `INTERFACE` - the service interface type

## Constructors

### Protected Constructor

```cangjie
protected init(iface: INTERFACE)
```

Constructs a new TBaseProcessor with the given interface.

**Parameters:**
- `iface: INTERFACE` - the service interface implementation

## Protected Fields

### `iface: INTERFACE`

The service interface implementation that handles the actual business logic.

### `processMap: HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit>`

Map of method names to their corresponding process functions. Each function takes a sequence ID, input protocol, output protocol, and service interface.

## Public Methods

### `getProcessMapView(): HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit>`

Returns the process map.

**Returns:**
- `HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit>` - the process function map

### `process(input: TProtocol, output: TProtocol): Unit`

Processes a Thrift message by routing it to the appropriate ProcessFunction. This method reads the incoming message, looks up the corresponding process function in the processMap, and executes it. If the method is unknown or an error occurs, appropriate error responses are generated.

**Parameters:**
- `input: TProtocol` - input protocol for reading the message
- `output: TProtocol` - output protocol for writing the response

**Throws:**
- `TException` - if an error occurs during processing

**Error Handling:**
- If the method name is not found in processMap, returns UNKNOWN_METHOD error
- If execution fails, returns INTERNAL_ERROR with error details

