package thrift4cj

/**
 * @brief A processor is a generic object which operates upon an input stream and writes to some output stream
 * This interface defines the contract for Thrift processors that handle
 * incoming protocol messages and generate appropriate responses.
 */
public interface TProcessor {
    /**
     * @brief Process an incoming message and generate a response
     * @param input The input protocol containing the incoming message
     * @param output The output protocol for writing the response
     */
    func process(input: TProtocol, output: TProtocol): Unit
}
