package thrift4cj

import std.collection.ArrayList
import std.core.Iterator
import std.core.Collection
import std.core.Hashable

type Storage<E> = ArrayList<E>

/**
 * @brief Thrift list implementation wrapping ArrayList.
 * Provides serializable list operations with type safety for Thrift protocol.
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
    public init(elements: Collection<E>) {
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
    public func add(all!: Collection<E>): Unit {
        storage.add(all: all)
    }

    public func clear(): Unit {
        storage.clear()
    }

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

    public func iterator(): Iterator<E> {
        return storage.iterator()
    }

    public operator func ==(other: TList<E>): Bool {
        storage == other.storage
    }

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

    /*
     * @throws TException if the element type mismatches `E`
     */
    public static func read(proto: TProtocol): TList<E> {
        let (elementType, size) = proto.readListBegin()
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

    public func write(proto: TProtocol): Unit {
        proto.writeListBegin(E.thriftType(), Int32(storage.size))
        for (element in storage) {
            element.write(proto)
        }
        proto.writeListEnd()
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()

        var itemHash: Int64 = 0
        for (item in storage.iterator()) {
            itemHash = itemHash ^ item.hashCode()
        }
        hasher.write(itemHash)
        return hasher.finish()
    }

    public func compare(that: TList<E>): Ordering {
        if (size > that.size) {
            return Ordering.GT
        }
        if (size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }

    public func toString(): String {
        "TList[size=${storage.size}]"
    }
}
