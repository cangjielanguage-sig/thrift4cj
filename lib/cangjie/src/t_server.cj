package thrift4cj

/**
 * Abstract server interface for Thrift servers.
 * This interface defines the contract for server implementations.
 */
public interface TServer {
    /**
     * The serve method fires up the server and gets things going.
     */
    func serve(): Unit

    /**
     * Stop the server. This is optional on a per-implementation basis.
     * Not all servers are required to be cleanly stoppable.
     */
    func stop(): Unit {}

    /**
     * Check if the server is currently serving.
     */
    func isServing(): Bool

    /**
     * Check if the server should stop.
     */
    func getShouldStop(): Bool

    /**
     * Set whether the server should stop.
     */
    func setShouldStop(shouldStop: Bool): Unit
}

/**
 * Server arguments structure that holds configuration for server creation.
 * Instead of factories, this uses functions to create new instances.
 */
public class ServerArgs {
    public let serverTransport: TServerTransport
    public var processor: (TTransport) -> TProcessor
    public var inputTransport: (TTransport) -> TTransport
    public var outputTransport: (TTransport) -> TTransport
    public var inputProtocol: (TTransport) -> TProtocol
    public var outputProtocol: (TTransport) -> TProtocol

    /**
     * Initialize the ServerArgs with a default transport.
     * @throws TApplicationException if no processor is configured
     * @throws TProtocolException if no input protocol is configured
     * @throws TProtocolException if no output protocol is configured
     */
    public init(transport: TServerTransport) {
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
     * Set the processor function.
     */
    public func setProcessor(processorFunc: (TTransport) -> TProcessor): ServerArgs {
        processor = processorFunc
        this
    }

    /**
     * Set the transport function for both input and output.
     */
    public func setTransport(transportFunc: (TTransport) -> TTransport): ServerArgs {
        inputTransport = transportFunc
        outputTransport = transportFunc
        this
    }

    /**
     * Set the input transport function.
     */
    public func setInputTransport(transportFunc: (TTransport) -> TTransport): ServerArgs {
        inputTransport = transportFunc
        this
    }

    /**
     * Set the output transport function.
     */
    public func setOutputTransport(transportFunc: (TTransport) -> TTransport): ServerArgs {
        outputTransport = transportFunc
        this
    }

    /**
     * Set the protocol function for both input and output.
     */
    public func setProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs {
        inputProtocol = protocolFunc
        outputProtocol = protocolFunc
        this
    }

    /**
     * Set the input protocol function.
     */
    public func setInputProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs {
        inputProtocol = protocolFunc
        this
    }

    /**
     * Set the output protocol function.
     */
    public func setOutputProtocol(protocolFunc: (TTransport) -> TProtocol): ServerArgs {
        outputProtocol = protocolFunc
        this
    }
}
