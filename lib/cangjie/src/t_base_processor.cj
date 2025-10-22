package thrift4cj

import std.collection.HashMap

/**
 * @brief Base processor implementation that handles message routing to appropriate process functions.
 * This class provides the core logic for processing Thrift messages and delegating them to
 * the appropriate handler methods.
 */
public open class TBaseProcessor<INTERFACE> <: TProcessor {
    protected let iface: INTERFACE
    protected let processMap = HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit>()

    /**
     * @brief Constructs a new TBaseProcessor with the given interface.
     * @param iface The service interface implementation
     */
    protected init(iface: INTERFACE) {
        this.iface = iface
    }

    /**
     * @brief Returns the process map.
     * @return The process function map
     */
    public func getProcessMapView(): HashMap<String, (Int32, TProtocol, TProtocol, INTERFACE) -> Unit> {
        this.processMap
    }

    /**
     * @brief Processes a Thrift message by routing it to the appropriate ProcessFunction.
     * @param input Input protocol for reading the message
     * @param output Output protocol for writing the response
     * @throws TException if an error occurs during processing
     */
    public func process(input: TProtocol, output: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (name, messageType, seqid) = input.readMessageBegin()

        // Try to find the process function for this method
        let fn = processMap.get(name)

        try {
            fn?(seqid, input, output, this.iface)
        } catch (e: Exception) { //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            let message = "Error executing method '${name}': ${e.message}"

            // Function execution failed, return error
            let x = TApplicationException(TApplicationException.INTERNAL_ERROR, message)
            output.writeMessageBegin(name, TMessageType.EXCEPTION, seqid)
            x.write(output)
            output.writeMessageEnd()
            output.getTransport().flush()
        }
        if (fn.isNone()) { // Unknown method, skip the message and return an error
            TProtocolUtil.skip(input, TType.STRUCT)
            input.readMessageEnd()

            let x = TApplicationException(TApplicationException.UNKNOWN_METHOD, "Invalid method name: '${name}'")

            output.writeMessageBegin(name, TMessageType.EXCEPTION, seqid)
            x.write(output)
            output.writeMessageEnd()
            output.getTransport().flush()
        }
    }
}
