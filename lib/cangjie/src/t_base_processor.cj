package thrift4cj

import std.collection.HashMap

/**
 * Base processor implementation that handles message routing to appropriate process functions.
 * This class provides the core logic for processing Thrift messages and delegating them to
 * the appropriate handler methods.
 */
public open class TBaseProcessor<INTERFACE> <: TProcessor {
    protected var iface: INTERFACE
    protected var processMap: HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit>

    /**
     * Constructs a new TBaseProcessor with the given interface and process function map.
     *
     * @param iface The service interface implementation
     * @param processFunctionMap Map of method names to process function closures
     */
    protected init(iface: INTERFACE, processFunctionMap: HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit>) {
        this.iface = iface
        this.processMap = processFunctionMap
    }

    /**
     * Returns the process map.
     *
     * @return The process function map
     */
    public func getProcessMapView(): HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit> {
        this.processMap
    }

    /**
     * Processes a Thrift message by routing it to the appropriate ProcessFunction.
     *
     * @param input Input protocol for reading the message
     * @param output Output protocol for writing the response
     * @throws TException if an error occurs during processing
     */
    public func process(input: TProtocol, output: TProtocol): Unit {
        let (name, messageType, seqid) = input.readMessageBegin()

        // Try to find the process function for this method
        if (let Some(fn) <- this.processMap.get(name)) {
            // Found the function, process the message
            try {
                // Call the process function directly
                fn(seqid, input, output, this.iface)
            } catch (e: Exception) {
                // Function execution failed, return error
                let x = TApplicationException(TApplicationException.INTERNAL_ERROR,
                    "Error executing method '${name}': ${e.message}")
                output.writeMessageBegin(name, TMessageType.EXCEPTION, seqid)
                x.write(output)
                output.writeMessageEnd()
                output.getTransport().flush()
            }
        } else {
            // Unknown method, skip the message and return an error
            TProtocolUtil.skip(input, TType.STRUCT.toByte())
            input.readMessageEnd()

            let x = TApplicationException(TApplicationException.UNKNOWN_METHOD, "Invalid method name: '${name}'")

            output.writeMessageBegin(name, TMessageType.EXCEPTION, seqid)
            x.write(output)
            output.writeMessageEnd()
            output.getTransport().flush()
        }
    }
}
