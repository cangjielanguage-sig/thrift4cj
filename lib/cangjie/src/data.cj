package thrift4cj

import std.collection.ArrayList
import std.collection.forEach
import std.core.Array
import std.core.Iterator

/**
 * @brief Binary data buffer that provides storage and manipulation for byte arrays.
 * Implements TSerializable for Thrift serialization, Hashable for collection usage,
 * and Comparable for sorting operations.
 */
public open class Data <: TSerializable<Data> & Hashable & Comparable<Data> {
    private var storage: Array<Byte>

    /**
     * @brief Returns the Thrift type identifier for Data objects.
     * @return The TType.STRING identifier used for binary data serialization
     */
    public static func thriftType(): TType {
        TType.STRING
    }

    /**
     * @brief Reads binary data from a Thrift protocol.
     * @param proto The protocol to read from
     * @return A new Data object containing the read bytes
     */
    public static func read(proto: TProtocol): Data {
        proto.readBinary()
    }

    /**
     * @brief Writes this Data object to a Thrift protocol.
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeBinary(this)
    }

    /**
     * @brief Creates an empty Data buffer.
     */
    public init() {
        storage = Array<Byte>()
    }

    /**
     * @brief Creates a Data buffer of specified size filled with a repeated byte value.
     * @param size The size of the buffer to create
     * @param repeat The byte value to fill the buffer with
     */
    public init(size: Int64, repeat!: Byte) {
        storage = Array<Byte>(size, repeat: repeat)
    }

    /**
     * @brief Creates a Data buffer initialized using a function.
     * @param size The size of the buffer to create
     * @param initElement Function that takes an index and returns the byte value for that position
     */
    public init(size: Int64, initElement!: (Int64) -> Byte) {
        storage = Array<Byte>(size, initElement)
    }

    /**
     * @brief Creates a Data buffer from an existing byte array.
     * @param array The byte array to wrap
     */
    public init(array: Array<Byte>) {
        storage = array
    }

    /**
     * @brief Creates a Data buffer from an ArrayList of bytes.
     * @param list The ArrayList of bytes to convert
     */
    public init(list: ArrayList<Byte>) {
        storage = list.toArray()
    }

    /**
     * @brief Creates a Data buffer from a UTF-8 string.
     * @param str The string to convert to bytes
     */
    public init(str: String) {
        storage = str.toArray()
    }

    /**
     * @brief Gets the size of the data buffer.
     * @return The number of bytes in the buffer
     */
    public open prop size: Int64 {
        get() {
            storage.size
        }
    }

    /**
     * @brief Gets the underlying storage array.
     * @return The internal byte array
     */
    public func getStorage(): Array<Byte> {
        return storage
    }

    /**
     * @brief Accesses a byte at the specified index.
     * @param index The index of the byte to access
     * @return The byte value at the given index
     */
    public open operator func [](index: Int64): Byte {
        storage[index]
    }

    /**
     * @brief Sets a byte value at the specified index.
     * @param index The index where to set the byte
     * @param value The byte value to set
     */
    public open operator func [](index: Int64, value!: Byte): Unit {
        storage[index] = value
    }

    /**
     * @brief Creates a slice of the data buffer for the specified range.
     * @param range The range of indices to slice
     * @return A new Data object containing the sliced bytes
     */
    public open operator func [](range: Range<Int64>): Data {
        Data(storage[range])
    }

    /**
     * @brief Creates an iterator over the bytes in this data buffer.
     * @return An iterator that yields each byte in sequence
     */
    public open func iterator(): Iterator<Byte> {
        storage.iterator()
    }

    /**
     * @brief Concatenates this data buffer with another Data object.
     * @param other The Data object to concatenate with
     * @return A new Data object containing the concatenated bytes
     */
    public open func concat(other: Data): Data {
        Data(storage.concat(other.toArray()))
    }

    /**
     * @brief Concatenates this data buffer with a byte array.
     * @param other The byte array to concatenate with
     * @return A new Data object containing the concatenated bytes
     */
    public open func concat(other: Array<Byte>): Data {
        Data(storage.concat(other))
    }

    /**
     * @brief Creates a slice of the data buffer starting at the specified position.
     * @param start The starting index for the slice
     * @param len The length of the slice
     * @return A new Data object containing the sliced bytes
     */
    public open func slice(start: Int64, len: Int64): Data {
        Data(storage.slice(start, len))
    }

    /**
     * @brief Creates a deep copy of this data buffer.
     * @return A new Data object with identical content
     */
    public open func clone(): Data {
        Data(storage.clone())
    }

    /**
     * @brief Converts this Data object to a byte array.
     * @return The underlying byte array
     */
    public open func toArray(): Array<Byte> {
        storage
    }

    /**
     * @brief Copies a portion of this data buffer to another data buffer.
     * @param dst The destination Data object to copy to
     * @param srcStart The starting index in the source buffer
     * @param dstStart The starting index in the destination buffer
     * @param copyLen The number of bytes to copy
     */
    public open func copyTo(dst: Data, srcStart: Int64, dstStart: Int64, copyLen: Int64): Unit {
        storage.copyTo(dst.storage, srcStart, dstStart, copyLen)
    }

    /**
     * @brief Compares this Data object with another for equality.
     * @param other The Data object to compare with
     * @return True if both objects contain identical bytes, false otherwise
     */
    public open operator func ==(other: Data): Bool {
        this.storage == other.storage
    }

    /**
     * @brief Compares this Data object with another for inequality.
     * @param other The Data object to compare with
     * @return True if the objects contain different bytes, false otherwise
     */
    public operator func !=(other: Data): Bool {
        !(this == other)
    }

    /**
     * @brief Computes a hash code for this Data object.
     * @return A hash code based on the content of the data buffer
     */
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 19))
        if (storage.size > 0) {
            storage |> forEach {e: UInt8 => hasher.value.write(e)}
        }
        hasher.value.finish()
    }

    /**
     * @brief Compares this Data object with another for ordering.
     * @param that The Data object to compare with
     * @return Ordering result (LT, EQ, or GT) based on size comparison
     */
    public func compare(that: Data): Ordering {
        if (this.size > that.size) {
            return Ordering.GT
        }
        if (this.size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }
}

extend Array<Byte> {
    /**
     * @brief Converts this byte array to a Data object.
     * @return A new Data object wrapping this array
     */
    public func toData(): Data {
        Data(this)
    }
}

extend Data {
    /**
     * @brief Append one Data buffer to another by allocating exact combined size.
     * Avoids repeated concatenations and intermediate allocations.
     * @param base Original buffer (left side)
     * @param extra Buffer to append (right side)
     * @return New Data containing base followed by extra
     */
    public static func append(base: Data, extra: Data): Data {
        if (extra.size == 0) {
            return base
        }
        if (base.size == 0) {
            // Avoid aliasing external mutable buffers by returning a copy rather than the original reference.
            return extra.clone()
        }
        let total = base.size + extra.size
        let out = Data(total, repeat: 0_u8)
        base.copyTo(out, 0, 0, base.size)
        extra.copyTo(out, 0, base.size, extra.size)
        out
    }
}

extend String {
    /**
     * @brief Converts this string to a Data object using UTF-8 encoding.
     * @return A new Data object containing the UTF-8 bytes of this string
     */
    public func toData(): Data {
        Data(toArray())
    }

    /**
     * @brief Creates a string from UTF-8 encoded data.
     * @param data The Data object containing UTF-8 encoded bytes
     * @return A new string decoded from the UTF-8 data
     */
    public static func fromUtf8(data: Data): String {
        String.fromUtf8(data.toArray())
    }
}
