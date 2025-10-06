package thrift4cj

/**
 * SSL/TLS transport parameters for configuring server sockets.
 * This class holds configuration parameters for SSL/TLS server connections.
 */
public class TSSLServerSocketTransportArgs <: AbstractServerTransportArgs<TSSLServerSocketTransportArgs> {
    public func self(): TSSLServerSocketTransportArgs {
        this
    }
}
