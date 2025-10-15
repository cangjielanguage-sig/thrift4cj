# TFileTransport

File-backed transport for Thrift operations. This transport provides file-based I/O for Thrift protocols, allowing data to be read from and written to files. It extends TEndpointTransport to provide message size tracking and configuration support.

## Class Declaration

```cangjie
public class TFileTransport <: TEndpointTransport
```

## Constructors

### File Constructor

```cangjie
public init(file: File)
```

Create transport from an existing File.

**Parameters:**
- `file: File` - the file object to use for I/O operations

### Filename Constructor

```cangjie
public init(filename: String)
```

Open file by name using ReadWrite mode (create if absent).

**Parameters:**
- `filename: String` - path to the file

**Throws:**
- `TTransportException.NOT_OPEN` - if the file cannot be opened

### Path Constructor

```cangjie
public init(path: Path)
```

Open file by path using ReadWrite mode (create if absent).

**Parameters:**
- `path: Path` - filesystem path

**Throws:**
- `TTransportException.NOT_OPEN` - if the file cannot be opened

### Configuration and File Constructor

```cangjie
public init(config: TConfiguration, file: File)
```

Create transport from an existing File with configuration.

**Parameters:**
- `config: TConfiguration` - configuration for the transport
- `file: File` - the file object to use for I/O operations

### Configuration and Filename Constructor

```cangjie
public init(config: TConfiguration, filename: String)
```

Open file by name using ReadWrite mode with configuration.

**Parameters:**
- `config: TConfiguration` - configuration for the transport
- `filename: String` - path to the file

**Throws:**
- `TTransportException.NOT_OPEN` - if the file cannot be opened

### Configuration and Path Constructor

```cangjie
public init(config: TConfiguration, path: Path)
```

Open file by path using ReadWrite mode with configuration.

**Parameters:**
- `config: TConfiguration` - configuration for the transport
- `path: Path` - filesystem path

**Throws:**
- `TTransportException.NOT_OPEN` - if the file cannot be opened

## Public Methods

### Transport State

#### `isOpen(): Bool` (override)

Check whether the underlying file is open.

**Returns:**
- `Bool` - true if the file is open, false otherwise

#### `close(): Unit` (override)

Close the file if open.

### I/O Operations

#### `read(size: Int32): Data` (override)

Read up to size bytes from the file.

**Parameters:**
- `size: Int32` - maximum number of bytes to read

**Returns:**
- `Data` - data read from the file, empty on EOF

#### `write(data: Data): Unit` (override)

Write provided bytes to the file. No-op for empty input.

**Parameters:**
- `data: Data` - the data to write to the file

**Throws:**
- `TTransportException.UNKNOWN` - if the file cannot be written

#### `flush(): Unit` (override)

Flush underlying buffers. Note: std.fs.File flush is a no-op, but this method also calls the parent class flush to reset message size tracking.

## Usage Example

```cangjie
// Create from filename
let transport1 = TFileTransport("data.bin")

// Create from Path
let path = Path("/tmp/thrift_data.bin")
let transport2 = TFileTransport(path)

// Create from existing File object
let file = File(Path("output.bin"), OpenMode.ReadWrite)
let transport3 = TFileTransport(file)

// Create with configuration
let config = TConfiguration.custom()
    .setMaxMessageSize(10 * 1024 * 1024)
    .build()
let transport4 = TFileTransport(config, "configured.bin")

// Use the transport
if (transport1.isOpen()) {
    let data = Data("Hello, Thrift!")
    transport1.write(data)
    transport1.flush()
    
    let read = transport1.read(100)
    println("Read ${read.size} bytes")
    
    transport1.close()
}
```

## File Mode

All constructors that open files use `OpenMode.ReadWrite`, which:
- Opens the file for both reading and writing
- Creates the file if it doesn't exist
- Allows random access (seek operations)

## Error Handling

The transport may throw `TTransportException` in the following cases:

- **NOT_OPEN**: File cannot be opened (constructor)
- **UNKNOWN**: File cannot be written to (write operation)
- **MESSAGE_SIZE_LIMIT**: Read size exceeds configured limits (inherited from TEndpointTransport)

## Notes

### Message Size Tracking

- Inherits message size tracking from `TEndpointTransport`
- Use configuration to set maximum message size limits
- `ensureReadBytesAvailable()` is called before read operations
- `flush()` resets message size tracking

### File Operations

- Read operations return empty Data on EOF or errors
- Write operations with empty data are no-ops
- Close is idempotent (safe to call multiple times)
- File must be explicitly closed to release resources

### Use Cases

- **Logging**: Write Thrift messages to file for audit trails
- **Persistence**: Store serialized Thrift objects
- **Batch Processing**: Read/write large datasets
- **Testing**: Mock transport for unit tests
- **Debugging**: Capture protocol traffic for analysis

### Performance Considerations

- No internal buffering beyond OS file system cache
- For better performance with many small writes, consider using TBufferedTransport
- Sequential access is more efficient than random access
- Flush calls ensure data is written but may impact performance

