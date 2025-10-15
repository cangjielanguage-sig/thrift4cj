# TByteArrayTransport

TByteArrayTransport implements TTransport using Data as storage. This is a simple in-memory transport for testing and small data operations. It provides efficient random access to buffered data with automatic growth and supports both reading and writing operations on the internal buffer.

## Class Declaration

```cangjie
public class TByteArrayTransport <: TEndpointTransport
```

## Constructors

### Default Constructor

```cangjie
public init()
```

Creates an empty transport.

### Data Constructor

```cangjie
public init(data: Data)
```

Constructor with initial data.

**Parameters:**
- `data: Data` - initial data to populate the transport buffer

### Capacity Constructor

```cangjie
public init(capacity: Int64)
```

Constructor with preallocated capacity.

**Parameters:**
- `capacity: Int64` - the initial capacity of the buffer in bytes

### Configuration Constructor

```cangjie
public init(config: TConfiguration)
```

Constructor with configuration.

**Parameters:**
- `config: TConfiguration` - the transport configuration

### Configuration and Capacity Constructor

```cangjie
public init(config: TConfiguration, capacity: Int64)
```

Constructor with configuration and preallocated capacity.

**Parameters:**
- `config: TConfiguration` - the transport configuration
- `capacity: Int64` - the initial capacity of the buffer in bytes

### Configuration and Data Constructor

```cangjie
public init(config: TConfiguration, data: Data)
```

Constructor with configuration and initial data.

**Parameters:**
- `config: TConfiguration` - the transport configuration
- `data: Data` - initial data to populate the transport buffer

## Public Methods

### I/O Operations

#### `read(size: Int32): Data`

Read data from the transport.

**Parameters:**
- `size: Int32` - the number of bytes to read

**Returns:**
- `Data` - the data read from the transport

**Throws:**
- `TTransportException` - if there is not enough data available

#### `write(data: Data): Unit`

Write data to the transport. The buffer automatically grows if needed using a 1.5x growth strategy.

**Parameters:**
- `data: Data` - the data to write to the transport

### Transport State

#### `isOpen(): Bool`

Check if the transport is open.

**Returns:**
- `Bool` - always true for in-memory transport

#### `open(): Unit`

Open the transport. No-op for in-memory transport.

#### `close(): Unit`

Close the transport. No-op for in-memory transport.

### Buffer Management

#### `getBuffer(): Data`

Get the current buffer.

**Returns:**
- `Data` - a slice of the buffer containing only the written data

#### `setBuffer(data: Data): Unit`

Set new data and reset position.

**Parameters:**
- `data: Data` - the new data to set as the buffer content

#### `clear(): Unit`

Clear the buffer and reset all positions to zero.

#### `getSize(): Int32`

Get the size of the buffer.

**Returns:**
- `Int32` - the number of bytes written to the buffer

### Position Management

#### `getReadPosition(): Int32`

Get the current read position.

**Returns:**
- `Int32` - the current read position in the buffer

#### `reset(): Unit`

Reset the read position to the beginning of the buffer.

### Data Availability

#### `hasMoreData(): Bool`

Check if there's more data to read.

**Returns:**
- `Bool` - true if there is more data available to read

#### `getRemainingSize(): Int32`

Get remaining data size.

**Returns:**
- `Int32` - the number of bytes remaining to be read

## Notes

- The buffer automatically grows when needed using a 1.5x growth strategy (similar to Java ArrayList)
- This transport is ideal for testing and small in-memory data operations
- Read and write operations maintain separate position pointers
- The transport is always considered "open" and open/close operations are no-ops

