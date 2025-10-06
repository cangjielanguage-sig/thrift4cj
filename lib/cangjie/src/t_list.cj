package thrift4cj

import std.collection.ArrayList
import std.core.Iterator
import std.core.Collection
import std.core.Hashable

type Storage<E> = ArrayList<E>

/**
 * TList
 */
public class TList<E> <: TSerializable<TList<E>> & Hashable & Comparable<TList<E>> where E <: TSerializable<E> & Hashable & Equatable<E> {
    let storage: Storage<E>

    public init() {
        storage = ArrayList<E>()
    }

    public init(capacity: Int64) {
        storage = ArrayList<E>(capacity)
    }

    public init(elements: Collection<E>) {
        storage = ArrayList<E>(elements)
    }

    /**
     * Create a list from an existing ArrayList.
     *
     * @param list the ArrayList to initialize with
     */
    public init(list: ArrayList<E>) {
        storage = list
    }

    public func contains(element: E): Bool {
        return storage.contains(element)
    }

    public func add(element: E): Unit {
        storage.add(element)
    }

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
     * Get the underlying ArrayList storage.
     *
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
