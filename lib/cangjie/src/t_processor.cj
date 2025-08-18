package thrift4cj

/**
 * A processor is a generic object which operates upon an input stream and writes to some output
 * stream.
 */
public interface TProcessor {
    func process(input: TProtocol, output: TProtocol): Unit
}
