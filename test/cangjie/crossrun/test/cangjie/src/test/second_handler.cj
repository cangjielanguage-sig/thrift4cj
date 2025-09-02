package thrift.test

/**
 * SecondHandler implements the SecondService interface
 */
public class SecondHandler <: SecondService {
    public init() {}

    public func secondtestString(thing: String): String {
        "testString(\"${thing}\")"
    }
}
