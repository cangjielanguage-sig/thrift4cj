package thrift4cj

import std.core.Array

/**
 * @brief Page data buffer with read and write positions.
 */
public class PageData {
    public var readPosition: Int
    public var writePosition: Int
    public var storage: Array<Byte>

    public init(arraySize: Int) {
        readPosition = 0
        writePosition = 0
        storage = Array<Byte>(arraySize, repeat: 0u8)
    }

    /**
     * @brief Create a page data buffer with the given array size and array.
     * @throws IllegalArgumentException if arraySize is less than the actual size of the array.
     */
    public init(arraySize: Int, array: Array<Byte>) {
        if (arraySize < array.size) {
            throw IllegalArgumentException("arraySize is less than array.size")
        }
        readPosition = 0
        writePosition = array.size
        storage = Array<Byte>(arraySize, repeat: 0u8)
        array.copyTo(storage, 0, 0, array.size)
    }

    public func reset(): Unit {
        readPosition = 0
        writePosition = 0
    }
}
