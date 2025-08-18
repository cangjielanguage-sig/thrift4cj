package thrift4cj

/**
 * Processes a single Thrift message using the given input and output protocols.
 *
 * Implementations typically read a request from `inProtocol` and write a response to `outProtocol`.
 */
public interface TProcessor {

    func process(inProtocol: TProtocol, outProtocol: TProtocol): Unit
}


