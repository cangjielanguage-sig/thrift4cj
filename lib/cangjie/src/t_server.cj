package thrift4cj

/**
 * @brief Abstract server interface for Thrift servers
 * This interface defines the contract for server implementations,
 * providing methods for starting, stopping, and managing server state.
 */
public interface TServer {
    /**
     * @brief The serve method fires up the server and gets things going.
     * This is the main entry point for server operation.
     */
    func serve(): Unit

    /**
     * @brief Stop the server.
     * This is optional on a per-implementation basis.
     * Not all servers are required to be cleanly stoppable.
     */
    func stop(): Unit {}

    /**
     * @brief Check if the server is currently serving.
     * @return True if the server is currently active and serving requests
     */
    func isServing(): Bool

    /**
     * @brief Check if the server should stop.
     * @return True if the server is scheduled to stop
     */
    func getShouldStop(): Bool

    /**
     * @brief Set whether the server should stop.
     * @param shouldStop True to signal the server to stop, false otherwise
     */
    func setShouldStop(shouldStop: Bool): Unit
}

/**
 * @brief Server arguments structure that holds configuration for server creation
 * Instead of factories, this uses functions to create new instances.
 * Provides a fluent API for configuring server components.
 */
public class ServerArgs {
    /**
     * @brief The server transport for accepting connections
     */
    public let serverTransport: TServerTransport

    /**
     * @brief Function that creates a processor from a transport
     */
    public var processor: (TTransport) -> TProcessor

    /**
     * @brief Function that creates an input transport from a base transport
     */
    public var inputTransport: (TTransport) -> TTransport

    /**
     * @brief Function that creates an output transport from a base transport
     */
    public var outputTransport: (TTransport) -> TTransport

    /**
     * @brief Function that creates an input protocol from a transport
     */
    public var inputProtocol: (TTransport) -> TProtocol

    /**
     * @brief Function that creates an output protocol from a transport
     */
    public var outputProtocol: (TTransport) -> TProtocol

    /**
     * @brief Max parallel requests
     */
    public var maxParallelRequests: Int64 = 512

    /**
     * @brief Creates a new ServerArgs with the specified server transport.
     * Sets default values that throw errors if not configured properly.
     * @param transport The server transport to use for accepting connections
     * @throws TApplicationException if no processor is configured
     * @throws TProtocolException if no input protocol is configured
     */
    public init(transport: TServerTransport) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        this.serverTransport = transport
        // Set default values that throw errors if not configured properly
        this.processor = {
            _ => throw TApplicationException(TApplicationException.INTERNAL_ERROR, "No processor configured")
        }
        this.inputTransport = {transport => transport}
        this.outputTransport = {transport => transport}
        this.inputProtocol = {
            transport => throw TProtocolException(TProtocolException.UNKNOWN, "No input protocol configured")
        }
        this.outputProtocol = {
            transport => throw TProtocolException(TProtocolException.UNKNOWN, "No output protocol configured")
        }
    }

    /**
     * @brief Set the processor function.
     * @param processorFunc Function that creates a processor from a transport
     * @return This ServerArgs instance for method chaining
     */
    public func setProcessor(processorFunc: (TTransport) -> TProcessor): ServerArgs {
        processor = processorFunc
        this
    }

    /**
     * @brief Set the transport function for both input and output.
     * @param transportFunc Function that transforms a transport
     * @return This ServerArgs instance for method chaining
     */
    public func setTransport(transportFunc: (TTransport) -> TTransport): ServerArgs {
        inputTransport = transportFunc
        outputTransport = transportFunc
        this
    }

    /**
     * @brief Set the input transport function
     * @param transportFunc Function that creates an input transport from a base transport
     * @return This ServerArgs instance for method chaining
     */
    public func setInputTransport(transportFunc: (TTransport) -> TTransport): ServerArgs {
        inputTransport = transportFunc
        this
    }

    /**
     * @brief Set the output transport function
     * @param transportFunc Function that creates an output transport from a base transport
     * @return This ServerArgs instance for method chaining
     */
    public func setOutputTransport(transportFunc: (TTransport) -> TTransport): ServerArgs {
        outputTransport = transportFunc
        this
    }

    /**
     * @brief Set the protocol function for both input and output
     * @param protocolFunc Function that creates a protocol from a transport
     * @return This ServerArgs instance for method chaining
     */
    public func setProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs {
        inputProtocol = protocolFunc
        outputProtocol = protocolFunc
        this
    }

    /**
     * @brief Set the input protocol function
     * @param protocolFunc Function that creates an input protocol from a transport
     * @return This ServerArgs instance for method chaining
     */
    public func setInputProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs {
        inputProtocol = protocolFunc
        this
    }

    /**
     * @brief Set the output protocol function
     * @param protocolFunc Function that creates an output protocol from a transport
     * @return This ServerArgs instance for method chaining
     */
    public func setOutputProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs {
        outputProtocol = protocolFunc
        this
    }

    /**
     * @brief Set the number of max parallel requests
     * @param maxParallelRequests Number of max parallel requests
     * @return This ServerArgs instance for method chaining
     */
    public func setMaxParallelRequests(maxParallelRequests: Int64): ServerArgs {
        this.maxParallelRequests = maxParallelRequests
        this
    }
}
