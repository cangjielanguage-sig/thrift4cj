package thrift4cj

import std.collection.HashSet

/**
 * @brief Thrift set implementation wrapping HashSet.
 * Provides serializable set operations with type safety for Thrift protocol.
 */
public class TSet<E> <: TSerializable<TSet<E>> & Hashable & Comparable<TSet<E>> where E <: TSerializable<E> & Hashable & Equatable<E> {
    private var storage: HashSet<E>

    /**
     * @brief Create an empty set with default capacity.
     */
    public init() {
        storage = HashSet<E>()
    }

    /**
     * @brief Create an empty set with a specified initial capacity.
     * @param capacity initial storage capacity
     */
    public init(capacity: Int64) {
        storage = HashSet<E>(capacity)
    }

    /**
     * @brief Create a set from a collection.
     * Duplicate elements are ignored according to set semantics.
     * @param elements initial elements to insert
     */
    public init(elements: Collection<E>) {
        storage = HashSet<E>(elements)
    }

    /**
     * @brief Create a set from an existing HashSet.
     * @param set the HashSet to initialize with
     */
    public init(set: HashSet<E>) {
        storage = set
    }

    public static func thriftType(): TType {
        TType.SET
    }

    /**
     * Number of elements in the set.
     */
    public prop size: Int64 {
        get() {
            storage.size
        }
    }

    /**
     * Get the underlying HashSet storage.
     *
     * @return the internal HashSet storage
     */
    public func getStorage(): HashSet<E> {
        storage
    }

    /**
     * Check if the set contains an element.
     */
    public func contains(element: E): Bool {
        storage.contains(element)
    }

    /**
     * Add an element to the set.
     *
     * @return true if the element was not present and was added; false otherwise
     */
    public func add(element: E): Bool {
        storage.add(element)
    }

    /**
     * Add all elements from a collection to the set.
     */
    public func add(all!: Collection<E>): Unit {
        storage.add(all: all)
    }

    /**
     * Remove an element from the set.
     *
     * @return true if the element existed and was removed; false otherwise
     */
    public func remove(element: E): Bool {
        storage.remove(element)
    }

    /**
     * Remove all elements from the set.
     */
    public func clear(): Unit {
        storage.clear()
    }

    /**
     * Iterator over elements in the set.
     */
    public func iterator(): Iterator<E> {
        storage.iterator()
    }

    /**
     * Read a `TSet<E>` from a Thrift protocol.
     * Validates element thrift type against `E`.
     *
     * @param proto protocol to read from
     * @throws TException if the element thrift type mismatches `E`
     */
    public static func read(proto: TProtocol): TSet<E> {
        let (elementType, size) = proto.readSetBegin()
        let set = TSet<E>()
        if (size > 0) {
            if (elementType.toByte() != E.thriftType().toByte()) {
                throw TException("Unexpected TSet Element Type")
            }

            for (_ in 0..size) {
                let element = E.read(proto)
                set.storage.add(element)
            }
        }

        proto.readSetEnd()
        set
    }

    /**
     * Write the set to a Thrift protocol.
     *
     * @param value set to write
     * @param proto target protocol
     */
    public func write(proto: TProtocol): Unit {
        proto.writeSetBegin(E.thriftType(), Int32(size))
        for (e in storage) {
            e.write(proto)
        }
        proto.writeSetEnd()
    }

    @OverflowWrapping
    public func hashCode(): Int64 {
        if (storage.size == 0) {
            return 0
        }
        var acc: Int64 = 0

        // Has been stolen from hashable.cj: private func hashCombine(seed: Int64, hashV: Int64): Int64
        let a: Int64 = -7046029254386353131
        for (e in storage) {
            let h = e.hashCode()
            // Order-independent: XOR accumulate per-element mixed hash so the result
            // does not depend on iteration order over the set.
            acc = acc ^ (h + a + (h << 6) + (h >> 2))
        }
        acc
    }

    public operator func ==(other: TSet<E>): Bool {
        storage == other.storage
    }

    public operator func !=(other: TSet<E>): Bool {
        storage != other.storage
    }

    public func compare(that: TSet<E>): Ordering {
        if (this.size > that.size) {
            return Ordering.GT
        }
        if (this.size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }

    public func toString(): String {
        "TSet[size=${storage.size}]"
    }
}
