package thrift4cj

import std.collection.ArrayList
import std.core.Iterator
import std.core.Collection
import std.core.Hashable

type Storage<E> = ArrayList<E>

/**
 * @brief Thrift list implementation wrapping ArrayList
 * Provides serializable list operations with type safety for Thrift protocol.
 * This generic list class supports all Thrift serializable element types and
 * implements standard collection interfaces for interoperability.
 */
public class TList<E> <: TSerializable<TList<E>> & Hashable & Comparable<TList<E>> where E <: TSerializable<E> & Hashable & Equatable<E> {
    let storage: Storage<E>

    /**
     * @brief Create an empty list with default capacity.
     */
    public init() {
        storage = ArrayList<E>()
    }

    /**
     * @brief Create an empty list with specified initial capacity.
     * @param capacity The initial capacity of the underlying storage
     */
    public init(capacity: Int64) {
        storage = ArrayList<E>(capacity)
    }

    /**
     * @brief Create a list from a collection of elements.
     * @param elements The collection of elements to initialize with
     */
    public init(elements: Collection<E>) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        storage = ArrayList<E>(elements)
    }

    /**
     * @brief Create a list from an existing ArrayList.
     * @param list the ArrayList to initialize with
     */
    public init(list: ArrayList<E>) {
        storage = list
    }

    /**
     * @brief Check if the list contains a specific element.
     * @param element The element to search for
     * @return True if the element is found, false otherwise
     */
    public func contains(element: E): Bool {
        return storage.contains(element)
    }

    /**
     * @brief Add an element to the end of the list.
     * @param element The element to add
     */
    public func add(element: E): Unit {
        storage.add(element)
    }

    /**
     * @brief Add all elements from a collection to the end of the list.
     * @param all The collection of elements to add
     */
    public func add(all!: Collection<E>): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        storage.add(all: all)
    }

    /**
     * @brief Clear all elements from the list
     */
    public func clear(): Unit {
        storage.clear()
    }

    /**
     * @brief Get the number of elements in the list
     * @return The size of the list
     */
    public prop size: Int64 {
        get() {
            return storage.size
        }
    }

    /**
     * @brief Get the underlying ArrayList storage.
     * @return the internal ArrayList storage
     */
    public func getStorage(): ArrayList<E> {
        storage
    }

    /**
     * @brief Get an iterator over the list elements
     * @return Iterator for traversing the list elements
     */
    public func iterator(): Iterator<E> {
        return storage.iterator()
    }

    /**
     * @brief Check if two lists are equal
     * @param other The other list to compare with
     * @return True if the lists contain the same elements in the same order
     */
    public operator func ==(other: TList<E>): Bool {
        storage == other.storage
    }

    /**
     * @brief Check if two lists are not equal
     * @param other The other list to compare with
     * @return True if the lists contain different elements or different order
     */
    public operator func !=(other: TList<E>): Bool {
        storage != other.storage
    }

    /**
     * @brief Returns the Thrift type identifier for lists.
     * @return TType.LIST
     */
    public static func thriftType(): TType {
        TType.LIST
    }

    /**
     * @brief Read a list from a Thrift protocol
     * @param proto The Thrift protocol to read from
     * @return A new TList containing the read elements
     * @throws TException if the element type mismatches `E`
     */
    public static func read(proto: TProtocol): TList<E> { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (elementType, size) = proto.readListBegin() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        var list = TList<E>()
        if (size > 0) {
            if (elementType.toByte() != E.thriftType().toByte()) {
                throw TException("Unexpected TList Element Type")
            }

            for (_ in 0..size) {
                let element = E.read(proto)
                list.storage.add(element)
            }
        }

        proto.readListEnd()
        return list
    }

    /**
     * @brief Write the list to a Thrift protocol
     * @param proto The Thrift protocol to write to
     */
    public func write(proto: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        proto.writeListBegin(E.thriftType(), Int32(storage.size))
        for (element in storage) {
            element.write(proto)
        }
        proto.writeListEnd()
    }

    /**
     * @brief Calculate hash code for the list
     * @return Hash code based on all elements in the list
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()

        var itemHash: Int64 = 0
        for (item in storage.iterator()) {
            itemHash = itemHash ^ item.hashCode()
        }
        hasher.write(itemHash)
        return hasher.finish()
    }

    /**
     * @brief Compare this list with another list
     * @param that The other list to compare with
     * @return Ordering based on list size comparison
     */
    public func compare(that: TList<E>): Ordering {
        if (size > that.size) {
            return Ordering.GT
        }
        if (size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }

    /**
     * @brief Get string representation of the list
     * @return String showing the list type and size
     */
    public func toString(): String {
        "TList[size=${storage.size}]"
    }
}
