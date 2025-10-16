package thrift4cj

import std.collection.HashSet

/**
 * @brief Thrift set implementation wrapping HashSet
 * Provides serializable set operations with type safety for Thrift protocol.
 * Implements TSerializable, Hashable, and Comparable interfaces for full
 * Thrift compatibility and standard collection operations.
 *
 * @tparam E The type of elements stored in the set, must implement TSerializable, Hashable, and Equatable
 */
public class TSet<E> <: TSerializable<TSet<E>> & Hashable & Comparable<TSet<E>> where E <: TSerializable<E> & Hashable & Equatable<E> {
    private var storage: HashSet<E>

    /**
     * @brief Create an empty set with default capacity
     */
    public init() {
        storage = HashSet<E>()
    }

    /**
     * @brief Create an empty set with a specified initial capacity
     * @param capacity Initial storage capacity
     */
    public init(capacity: Int64) {
        storage = HashSet<E>(capacity)
    }

    /**
     * @brief Create a set from a collection
     * Duplicate elements are ignored according to set semantics.
     * @param elements Initial elements to insert
     */
    public init(elements: Collection<E>) {
        storage = HashSet<E>(elements)
    }

    /**
     * @brief Create a set from an existing HashSet
     * @param set The HashSet to initialize with
     */
    public init(set: HashSet<E>) {
        storage = set
    }

    /**
     * @brief Get the Thrift type for this set
     * @return TType.SET
     */
    public static func thriftType(): TType {
        TType.SET
    }

    /**
     * @brief Number of elements in the set
     * @return The number of elements currently stored in the set
     */
    public prop size: Int64 {
        get() {
            storage.size
        }
    }

    /**
     * @brief Get the underlying HashSet storage
     * @return The internal HashSet storage
     */
    public func getStorage(): HashSet<E> {
        storage
    }

    /**
     * @brief Check if the set contains an element
     * @param element The element to search for
     * @return True if the element is present in the set, false otherwise
     */
    public func contains(element: E): Bool {
        storage.contains(element)
    }

    /**
     * @brief Add an element to the set
     * @param element The element to add
     * @return True if the element was not present and was added, false otherwise
     */
    public func add(element: E): Bool {
        storage.add(element)
    }

    /**
     * @brief Add all elements from a collection to the set
     * @param all Collection of elements to add
     */
    public func add(all!: Collection<E>): Unit {
        storage.add(all: all)
    }

    /**
     * @brief Remove an element from the set
     * @param element The element to remove
     * @return True if the element existed and was removed, false otherwise
     */
    public func remove(element: E): Bool {
        storage.remove(element)
    }

    /**
     * @brief Remove all elements from the set
     */
    public func clear(): Unit {
        storage.clear()
    }

    /**
     * @brief Get an iterator over elements in the set
     * @return Iterator over all elements in the set
     */
    public func iterator(): Iterator<E> {
        storage.iterator()
    }

    /**
     * @brief Read a TSet from a Thrift protocol
     * Validates element thrift type against E.
     * @param proto Protocol to read from
     * @return New TSet instance with elements read from the protocol
     * @throws TException if the element thrift type mismatches E
     */
    public static func read(proto: TProtocol): TSet<E> {
        let (elementType, size) = proto.readSetBegin()
        let set = TSet<E>(Int64(size))
        if (size > 0) {
            if (elementType.toByte() != E.thriftType().toByte()) {
                throw TException("Unexpected TSet Element Type")
            }
            // Ensure at least minimal bytes are available for set elements
            proto.ensureReadBytesAvailable(elementType, Int64(size))

            for (_ in 0..size) {
                let element = E.read(proto)
                set.storage.add(element)
            }
        }

        proto.readSetEnd()
        set
    }

    /**
     * @brief Write the set to a Thrift protocol
     * @param proto Target protocol to write to
     */
    public func write(proto: TProtocol): Unit {
        proto.writeSetBegin(E.thriftType(), Int32(size))
        for (e in storage) {
            e.write(proto)
        }
        proto.writeSetEnd()
    }

    /**
     * @brief Calculate hash code for the set
     * @return Hash code for the set
     */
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

    /**
     * @brief Check if two sets are equal
     * @param other The other set to compare with
     * @return True if the sets contain the same elements, false otherwise
     */
    public operator func ==(other: TSet<E>): Bool {
        storage == other.storage
    }

    /**
     * @brief Check if two sets are not equal
     * @param other The other set to compare with
     * @return True if the sets contain different elements, false otherwise
     */
    public operator func !=(other: TSet<E>): Bool {
        storage != other.storage
    }

    /**
     * @brief Compare two sets for ordering
     * @param that The other set to compare with
     * @return Ordering based on set size (GT if this is larger, LT if smaller, EQ if equal)
     */
    public func compare(that: TSet<E>): Ordering {
        if (this.size > that.size) {
            return Ordering.GT
        }
        if (this.size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }

    /**
     * @brief Get string representation of the set
     * @return String representation showing the set size
     */
    public func toString(): String {
        "TSet[size=${storage.size}]"
    }
}
