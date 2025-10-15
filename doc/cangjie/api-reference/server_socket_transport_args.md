# ServerSocketTransportArgs

ServerSocketTransportArgs extends AbstractServerTransportArgs for server socket configuration. This class provides configuration options for server socket transport in Thrift services. It allows setting and retrieving the underlying TcpServerSocket instance.

## Class Declaration

```cangjie
public class ServerSocketTransportArgs <: AbstractServerTransportArgs<ServerSocketTransportArgs>
```

## Instance Methods

### Configuration

#### `serverSocket(serverSocket: TcpServerSocket): ServerSocketTransportArgs`

Set the server socket.

**Parameters:**
- `serverSocket: TcpServerSocket` - the server socket to use

**Returns:**
- `ServerSocketTransportArgs` - this instance for method chaining

#### `getServerSocket(): ?TcpServerSocket`

Get the server socket.

**Returns:**
- `?TcpServerSocket` - the server socket or None if not set

### Overrides

#### `self(): ServerSocketTransportArgs` (override)

Returns this instance for method chaining.

**Returns:**
- `ServerSocketTransportArgs` - this instance

