package thrift4cj

/**
 * @brief SSL/TLS transport parameters for configuring server sockets
 * This class holds configuration parameters for SSL/TLS server connections,
 * extending `AbstractServerTransportArgs` to provide common socket settings
 * along with SSL/TLS specific options.
 */
public class TSSLServerSocketTransportArgs <: AbstractServerTransportArgs<TSSLServerSocketTransportArgs> {
    /**
     * @brief Return this instance for method chaining
     * @return This TSSLServerSocketTransportArgs instance
     */
    public func self(): TSSLServerSocketTransportArgs {
        this
    }
}
