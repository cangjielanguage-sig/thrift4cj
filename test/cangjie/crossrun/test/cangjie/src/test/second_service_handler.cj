package thrift.test

/**
 * SecondServiceHandler implements the SecondService interface
 */
public class SecondServiceHandler <: Thrift_SecondService {
    public init() {}

    public func secondtestString(thing: String): String {
        return "testString(\"" + thing + "\")"
    }
}
