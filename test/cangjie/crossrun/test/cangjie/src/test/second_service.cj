package thrift.test

/**
 * SecondService interface
 * Prints 'testString("%s")' with thing as '%s'
 * @param string thing - the string to print
 * @return string - returns the string 'thing'
 */
public interface SecondService {
    func secondtestString(thing: String): String
}
