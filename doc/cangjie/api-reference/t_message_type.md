# TMessageType

Enumeration of Thrift message types. Defines the types of messages that can be sent in Thrift RPC communication. Each message type has a corresponding integer and byte representation used in the Thrift protocol.

## Enum Declaration

```cangjie
public enum TMessageType <: Equatable<TMessageType>
```

## Enum Values

### `CALL`
Request message from client to server. Initiates an RPC call.

**Value:** 1

### `REPLY`
Response message from server to client. Returns the result of an RPC call.

**Value:** 2

### `EXCEPTION`
Exception message indicating an error occurred during RPC processing.

**Value:** 3

### `ONEWAY`
One-way message that does not expect a response.

**Value:** 4

## Instance Methods

### `toInt32(): Int32`

Convert this message type to its 32-bit integer representation.

**Returns:**
- `Int32` - the integer value used in the protocol

**Value Mapping:**
- CALL → 1
- REPLY → 2
- EXCEPTION → 3
- ONEWAY → 4

### `toByte(): Byte`

Convert this message type to its byte representation.

**Returns:**
- `Byte` - the byte value used in the protocol

**Value Mapping:**
- CALL → 1
- REPLY → 2
- EXCEPTION → 3
- ONEWAY → 4

### `==(other: TMessageType): Bool`

Check if two message types are equal.

**Parameters:**
- `other: TMessageType` - the other message type to compare with

**Returns:**
- `Bool` - true if the message types are the same, false otherwise

## Static Methods

### `fromByte(byte: Byte): TMessageType`

Create a TMessageType from a byte value.

**Parameters:**
- `byte: Byte` - the byte value from the protocol

**Returns:**
- `TMessageType` - the corresponding TMessageType

**Throws:**
- `TProtocolException` - if the byte value is invalid

## Usage Example

```cangjie
// Create message types
let callType = TMessageType.CALL
let replyType = TMessageType.REPLY
let exceptionType = TMessageType.EXCEPTION
let onewayType = TMessageType.ONEWAY

// Convert to integer
let value = callType.toInt32()  // Returns 1

// Convert to byte
let byteValue = replyType.toByte()  // Returns 2u8

// Compare message types
if (callType == TMessageType.CALL) {
    println("This is a CALL message")
}

// Parse from byte
let parsed = TMessageType.fromByte(3u8)  // Returns EXCEPTION

// Use in protocol writing
let protocol: TProtocol = TBinaryProtocol(transport)
protocol.writeMessageBegin("myMethod", TMessageType.CALL, 1)

// Use in protocol reading
let (name, msgType, seqId) = protocol.readMessageBegin()
match (msgType) {
    case TMessageType.CALL =>
        println("Processing RPC call")
    case TMessageType.REPLY =>
        println("Processing RPC reply")
    case TMessageType.EXCEPTION =>
        println("Processing exception")
    case TMessageType.ONEWAY =>
        println("Processing one-way message")
}
```

## Message Type Semantics

### CALL
- **Direction:** Client → Server
- **Purpose:** Initiate an RPC method call
- **Response:** Expects REPLY or EXCEPTION
- **Use Case:** Standard request/response RPC

### REPLY
- **Direction:** Server → Client
- **Purpose:** Return successful result of RPC call
- **Response:** None (terminal message)
- **Use Case:** Normal RPC response

### EXCEPTION
- **Direction:** Server → Client
- **Purpose:** Report error during RPC processing
- **Response:** None (terminal message)
- **Use Case:** Error conditions, application exceptions

### ONEWAY
- **Direction:** Client → Server
- **Purpose:** Fire-and-forget message
- **Response:** None expected
- **Use Case:** Notifications, logging, asynchronous operations

## Protocol Flow Examples

### Standard RPC (Request/Response)
```
Client                    Server
  |                         |
  |------ CALL ------------>|
  |                         |
  |<----- REPLY/EXCEPTION --|
  |                         |
```

### One-Way RPC
```
Client                    Server
  |                         |
  |------ ONEWAY ---------->|
  |                         |
  (no response expected)
```

### Error Handling
```
Client                    Server
  |                         |
  |------ CALL ------------>|
  |                  (error occurs)
  |<----- EXCEPTION --------|
  |                         |
```

## Error Handling

Invalid byte values throw `TProtocolException`:
```cangjie
try {
    let msgType = TMessageType.fromByte(99u8)  // Invalid value
} catch (e: TProtocolException) {
    println("Invalid message type: ${e.message}")
}
```

## Notes

- Message types are fundamental to Thrift RPC protocol
- Every Thrift message begins with a header containing the message type
- ONEWAY messages skip response handling for better performance
- EXCEPTION messages use TApplicationException for error details
- Value encoding is consistent across all Thrift implementations
- Thread-safe (enum values are immutable)
- Equatable for comparison operations

