package thrift4cj

import std.collection.ArrayList
import std.core.Array
import std.core.Iterator

/**
 * @brief Binary data buffer which could be extended in size and reused
 * This class provides a resizable binary data buffer that implements the Data interface.
 * It uses an ArrayList internally for efficient memory management and allows for
 * dynamic resizing while maintaining data integrity.
 */
public class ReusableData <: Data {
    private var arrayListStorage: ArrayList<Byte>

    /**
     * @brief Constructs a ReusableData with specified initial capacity
     * @param initialCapacity The initial capacity of the buffer
     */
    public init(initialCapacity: Int64) {
        arrayListStorage = ArrayList<Byte>(initialCapacity, {_ => 0})
    }

    protected init(arrayData: Array<Byte>) {
        arrayListStorage = ArrayList<Byte>(arrayData)
    }

    /**
     * @brief Constructs a ReusableData with specified size filled with a repeated value
     * @param size The size of the buffer
     * @param repeat The byte value to fill the buffer with
     */
    public init(size: Int64, repeat!: Byte) {
        arrayListStorage = ArrayList<Byte>(size, {_ => repeat})
    }

    /**
     * @brief Constructs a ReusableData with specified size using an initializer function
     * @param size The size of the buffer
     * @param initElement Function that provides the initial value for each index
     */
    public init(size: Int64, initElement!: (Int64) -> Byte) {
        arrayListStorage = ArrayList<Byte>(size, initElement)
    }

    /**
     * @brief Gets the underlying ArrayList buffer
     * @return The ArrayList containing the binary data
     */
    public prop buffer: ArrayList<Byte> {
        get() {
            arrayListStorage
        }
    }

    /**
     * @brief Gets the size of the data buffer
     * @return The number of bytes in the buffer
     */
    public override prop size: Int64 {
        get() {
            arrayListStorage.size
        }
    }

    /**
     * @brief Gets a byte at the specified index
     * @param index The index to access
     * @return The byte at the specified index
     */
    public operator override func [](index: Int64): Byte { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '[]' that violates usage habits.
        arrayListStorage[index]
    }

    /**
     * @brief Sets a byte at the specified index
     * @param index The index to set
     * @param value The byte value to set
     */
    public operator override func [](index: Int64, value!: Byte): Unit { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '[]' that violates usage habits.
        arrayListStorage[index] = value
    }

    /**
     * @brief Gets a slice of data as a new ReusableData instance
     * @param range The range of indices to slice
     * @return A new ReusableData containing the sliced data
     */
    public operator override func [](range: Range<Int64>): Data { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '[]' that violates usage habits.
        ReusableData(toArray()[range])
    }

    /**
     * @brief Returns an iterator over the bytes in the buffer
     * @return An iterator for the data
     */
    public override func iterator(): Iterator<Byte> {
        arrayListStorage.iterator()
    }

    /**
     * @brief Concatenates this data with another Data object
     * @param other The other Data to concatenate with
     * @return A new ReusableData containing the concatenated data
     */
    public override func concat(other: Data): Data {
        ReusableData(arrayListStorage.toArray().concat(other.toArray()))
    }

    /**
     * @brief Concatenates this data with a byte array
     * @param other The byte array to concatenate with
     * @return A new ReusableData containing the concatenated data
     */
    public override func concat(other: Array<Byte>): Data {
        ReusableData(arrayListStorage.toArray().concat(other))
    }

    /**
     * @brief Creates a slice of the data
     * @param start The starting index of the slice
     * @param len The length of the slice
     * @return A new ReusableData containing the sliced data
     */
    public override func slice(start: Int64, len: Int64): Data {
        ReusableData(arrayListStorage.toArray().slice(start, len))
    }

    /**
     * @brief Creates a deep copy of this data
     * @return A new ReusableData with a copy of the data
     */
    public override func clone(): Data {
        ReusableData(arrayListStorage.toArray())
    }

    /**
     * @brief Converts the data to a byte array
     * @return A byte array containing the data
     */
    public override func toArray(): Array<Byte> {
        arrayListStorage.toArray()
    }

    /**
     * @brief Copies data from this buffer to another Data object
     * @param dst The destination Data object
     * @param srcStart The starting index in this buffer
     * @param dstStart The starting index in the destination
     * @param copyLen The number of bytes to copy
     */
    public override func copyTo(dst: Data, srcStart: Int64, dstStart: Int64, copyLen: Int64): Unit {
        if (let Some(reusableData) <- (dst as ReusableData)) {
            reusableData
                .arrayListStorage
                .add(all: reusableData.arrayListStorage[srcStart..srcStart + copyLen], at: dstStart)
        } else {
            unsafe {
                arrayListStorage.getRawArray().copyTo(dst.getStorage(), srcStart, dstStart, copyLen)
            }
        }
    }

    /**
     * @brief Compares this ReusableData with another Data object for equality
     * @param other The other Data object to compare with
     * @return True if both objects are ReusableData with equal content, false otherwise
     */
    public operator override func ==(other: Data): Bool {
        return if (let Some(otherData) <- (other as ReusableData)) {
            this.arrayListStorage == otherData.arrayListStorage
        } else {
            false
        }
    }
}
