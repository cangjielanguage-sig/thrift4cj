package thrift4cj

import std.net.TcpSocket
import std.net.IPSocketAddress

/**
 * TSocket implements TTransport using a network socket.
 * This is a simple socket transport for network communication.
 */
public class TSocket <: TEndpointTransport {
    private let socket: TcpSocket
    private let timeout: Int32

    /**
     * Constructor with an existing socket
     */
    public init(socket: TcpSocket) {
        this.socket = socket
        this.timeout = 0
    }

    /**
     * Constructor with socket and timeout
     */
    public init(socket: TcpSocket, timeout: Int32) {
        this.socket = socket
        this.timeout = timeout
    }

    /**
     * Constructor with socket and configuration
     */
    public init(config: TConfiguration, socket: TcpSocket) {
        super(config: config)
        this.socket = socket
        this.timeout = 0
    }

    /**
     * Constructor with socket, timeout, and configuration
     */
    public init(config: TConfiguration, socket: TcpSocket, timeout: Int32) {
        super(config: config)
        this.socket = socket
        this.timeout = timeout
    }

    /**
     * Get the underlying socket
     */
    public func getSocket(): ?TcpSocket {
        socket
    }

    /**
     * Get the timeout value
     */
    public func getTimeout(): Int32 {
        timeout
    }

    /**
     * Check if the transport is open
     */
    public func isOpen(): Bool {
        return !socket.isClosed()
    }

    /**
     * Open the transport
     */
    public func open(): Unit {
        // Implementation would depend on the specific use case
    }

    /**
     * Close the transport
     */
    public func close(): Unit {
        socket.close()
    }

    /**
     * Read data from the socket
     */
    public func read(size: Int32): Data {
        let data = Array<Byte>(Int64(size)) {_ => 0}
        var remaining = size
        var offset = 0
        while (remaining > 0) {
            let bytesRead = socket.read(data[offset..])
            if (bytesRead == 0) {
                throw TTransportException(TTransportException.END_OF_FILE, "End of file")
            }
            remaining -= Int32(bytesRead)
            offset += bytesRead
        }
        countConsumedMessageBytes(data.size)
        return data
    }

    /**
     * Write data to the socket
     */
    public func write(data: Data): Unit {
        socket.write(data)
    }

    /**
     * Flush the transport
     */
    public override func flush(): Unit {
        socket.flush()
        super.flush()
    }
}
