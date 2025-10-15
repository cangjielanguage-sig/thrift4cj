# ProcessFunction

Abstract base class for process functions in Thrift services. This class handles the common processing logic for Thrift method calls, including protocol reading, error handling, and response writing.

## Class Declaration

```cangjie
public abstract class ProcessFunction<ServiceInterface, InArg, OutArg> 
where InArg <: TSerializable<InArg>, OutArg <: TSerializable<OutArg>
```

**Type Parameters:**
- `ServiceInterface` - the type of the service interface
- `InArg` - the input argument type that must be serializable
- `OutArg` - the output argument type that must be serializable

## Constructors

### Constructor

```cangjie
public init(name: String)
```

Constructs a new ProcessFunction instance.

**Parameters:**
- `name: String` - the name of the method this process function handles

## Public Methods

### `process(seqid: Int32, iprot: TProtocol, oprot: TProtocol, iface: ServiceInterface): Unit`

Processes a Thrift method call. This method handles the complete lifecycle of a Thrift method call including reading arguments, processing the request, handling errors, and writing responses.

**Parameters:**
- `seqid: Int32` - the sequence ID of the message
- `iprot: TProtocol` - input protocol for reading the request
- `oprot: TProtocol` - output protocol for writing the response
- `iface: ServiceInterface` - the service interface instance to call the method on

**Throws:**
- `Exception` - if the protocol error occurs

### `getMethodName(): String`

Gets the name of the method this process function handles.

**Returns:**
- `String` - the method name

## Protected Methods

### `rethrowUnhandledExceptions(): Bool`

Determines whether unhandled exceptions should be rethrown. Default implementation returns false.

**Returns:**
- `Bool` - true if unhandled exceptions should be rethrown, false otherwise

### `isOneway(): Bool`

Determines if this is a one-way method call. Must be implemented by subclasses.

**Returns:**
- `Bool` - true if this is a one-way method, false otherwise

### `processEndpoint(iface: ServiceInterface, args: InArg): OutArg`

Processes the endpoint by calling the actual service method. Must be implemented by subclasses.

**Parameters:**
- `iface: ServiceInterface` - the service interface instance
- `args: InArg` - the input arguments

**Returns:**
- `OutArg` - the output result

### `readArgsInstance(iprot: TProtocol): InArg`

Reads the input arguments from the protocol. Must be implemented by subclasses.

**Parameters:**
- `iprot: TProtocol` - the input protocol to read from

**Returns:**
- `InArg` - the deserialized input arguments

