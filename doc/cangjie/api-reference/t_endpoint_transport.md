# TEndpointTransport

Base transport with endpoint-oriented message size tracking and configuration. This abstract class provides message size tracking capabilities for Thrift transports. It includes configuration support, message size limits, and consumption tracking to prevent resource exhaustion attacks and ensure proper message handling.

## Class Declaration

```cangjie
public abstract class TEndpointTransport <: TTransport
```

## Constructor

### Configuration Constructor

```cangjie
public init(config: ?TConfiguration = None)
```

Creates a new endpoint transport with the given configuration.

**Parameters:**
- `config: ?TConfiguration` - optional configuration object (uses default if None)

## Protected Fields

### `knownMessageSize: Int64`

The currently known message size. Used to track the total expected size of the current message being processed.

### `remainingMessageSize: Int64`

The number of bytes remaining in the current message budget. Decremented as bytes are consumed.

## Public Methods

### Configuration

#### `getConfiguration(): TConfiguration`

Returns the configuration associated with this transport.

**Returns:**
- `TConfiguration` - the TConfiguration object used by this transport

#### `getMaxFrameSize(): Int`

Returns the maximum allowed frame size from the configuration.

**Returns:**
- `Int` - the maximum allowed frame size in bytes

#### `setMaxFrameSize(maxFrameSize: Int): Unit`

Updates the maximum allowed frame size in the configuration.

**Parameters:**
- `maxFrameSize: Int` - the new maximum allowed frame size in bytes

### Message Size Management

#### `updateKnownMessageSize(size: Int64): Unit`

Updates known message size while preserving already-consumed bytes. This method is typically called after reading a frame header to update the known message size while preserving the count of already-consumed bytes.

**Parameters:**
- `size: Int64` - the new known message size (0 to reset to maximum)

**Throws:**
- `TTransportException` - when new size is invalid or limits exceeded

#### `ensureReadBytesAvailable(numBytes: Int64): Unit`

Ensures that the specified number of bytes are available for reading. Throws an exception if fewer than the requested number of bytes remain or if the requested number is negative.

**Parameters:**
- `numBytes: Int64` - the number of bytes that must be available

**Throws:**
- `TTransportException` - when remaining capacity is insufficient

#### `flush(): Unit` (override)

Flushes the transport and resets message size tracking. This method resets the consumed message size to the maximum allowed, effectively clearing the current message tracking state.

## Protected Methods

### `getMaxMessageSize(): Int64`

Returns the maximum allowed message size from the configuration.

**Returns:**
- `Int64` - the maximum allowed message size in bytes

### `resetConsumedMessageSize(newSize: Int64): Unit`

Resets remainingMessageSize to the configured maximum.

**Parameters:**
- `newSize: Int64` - the new message size (negative values reset to maximum)

**Throws:**
- `TTransportException` - when attempting to grow beyond known size

### `countConsumedMessageBytes(numBytes: Int64): Unit`

Consumes numBytes from the remaining message budget.

**Parameters:**
- `numBytes: Int64` - the number of bytes to consume

**Throws:**
- `TTransportException` - when consumption exceeds remaining bytes

## Usage Notes

### Message Size Tracking

The class maintains two key counters:
- **knownMessageSize**: The total size of the current message
- **remainingMessageSize**: How many bytes are still available to read

### Security Features

- **Automatic Limit Enforcement**: Prevents reading beyond configured message size limits
- **Resource Exhaustion Protection**: Guards against attacks that attempt to consume excessive memory
- **Frame Size Control**: Limits individual frame sizes for efficient processing

### Typical Workflow

1. Transport is created with a configuration
2. Message size tracking is initialized to maximum allowed size
3. As data is read, `countConsumedMessageBytes()` updates the remaining budget
4. `ensureReadBytesAvailable()` validates that requested reads won't exceed limits
5. `flush()` resets the tracking state for the next message

### Subclass Responsibilities

Subclasses must implement the abstract methods from `TTransport`:
- `read(size: Int32): Data`
- `write(data: Data): Unit`
- `isOpen(): Bool`
- `open(): Unit`
- `close(): Unit`

Subclasses should call `countConsumedMessageBytes()` after reading data to maintain proper tracking.

## Error Handling

All limit violations throw `TTransportException` with `MESSAGE_SIZE_LIMIT` type, making it easy to identify and handle size-related errors uniformly.

