package thrift4cj

import std.collection.HashMap

/**
 * @brief Thrift map implementation wrapping HashMap
 * Provides serializable key-value mapping with type safety for Thrift protocol.
 * This generic map class supports all Thrift serializable key and value types
 * and implements standard collection interfaces for interoperability.
 */
public class TMap<K, V> <: TSerializable<TMap<K, V>> & Hashable & Comparable<TMap<K, V>> where K <: TSerializable<K> & Hashable & Equatable<K>,
    V <: TSerializable<V> & Hashable & Equatable<V> {
    private var storage: HashMap<K, V>

    /**
     * @brief Create an empty map with default capacity.
     */
    public init() {
        storage = HashMap<K, V>()
    }

    /**
     * @brief Create an empty map with a specified initial capacity.
     * @param capacity initial storage capacity
     */
    public init(capacity: Int64) {
        storage = HashMap<K, V>(capacity)
    }

    /**
     * @brief Create a map from a collection of (key, value) pairs.
     * If duplicate keys exist, the last value wins.
     * @param elements initial pairs to insert
     */
    public init(elements: Collection<(K, V)>) { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        storage = HashMap<K, V>(elements)
    }

    /**
     * @brief Create a map from an existing HashMap.
     * @param map the HashMap to initialize with
     */
    public init(map: HashMap<K, V>) {
        storage = map
    }

    /**
     * @brief Returns the Thrift type identifier for maps
     * @return TType.MAP
     */
    public static func thriftType(): TType {
        TType.MAP
    }

    /**
     * @brief Number of entries in the map
     * @return The size of the map
     */
    public prop size: Int64 {
        get() {
            storage.size
        }
    }

    /**
     * @brief Get the underlying HashMap storage
     * @return The internal HashMap storage
     */
    public func getStorage(): HashMap<K, V> {
        storage
    }

    /**
     * @brief Get the value associated with a key
     * @param key The key to look up
     * @return Some(value) if present, otherwise None
     */
    public func get(key: K): ?V {
        storage.get(key)
    }

    /**
     * @brief Check if the map contains a key
     * @param key The key to search for
     * @return True if the key is present, false otherwise
     */
    public func contains(key: K): Bool {
        storage.contains(key)
    }

    /**
     * @brief Add a key-value pair
     * @param key The key to add
     * @param value The value to associate with the key
     * @return Previous value as ?V if the key existed, otherwise None
     */
    public func add(key: K, value: V): ?V {
        storage.add(key, value)
    }

    /**
     * @brief Add all key-value pairs from a collection
     * If duplicate keys exist, the last value wins.
     * @param all The collection of key-value pairs to add
     */
    public func add(all!: Collection<(K, V)>): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        storage.add(all: all)
    }

    /**
     * @brief Remove a key if present
     * @param key The key to remove
     * @return Option.Some(value) if the key existed, otherwise Option.None
     */
    public func remove(key: K): Option<V> {
        storage.remove(key)
    }

    /**
     * @brief Remove all entries
     */
    public func clear(): Unit {
        storage.clear()
    }

    /**
     * @brief Get an iterator over (key, value) pairs
     * @return Iterator for traversing the map entries
     */
    public func iterator(): Iterator<(K, V)> {
        storage.iterator()
    }

    /**
     * @brief Read a TMap<K, V> from a Thrift protocol
     * Validates key/value thrift types when size > 0.
     * @param proto Protocol to read from
     * @return A new TMap containing the read key-value pairs
     * @throws TException if key or value thrift types mismatch K/V
     */
    public static func read(proto: TProtocol): TMap<K, V> { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (keyType, valueType, size) = proto.readMapBegin() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        let map = TMap<K, V>()
        if (size > 0) {
            if (keyType.toByte() != K.thriftType().toByte()) {
                throw TException(
                    "Unexpected TMap Key Type expected ${K.thriftType().toByte()} actual ${keyType.toByte()} size ${size}")
            }
            if (valueType.toByte() != V.thriftType().toByte()) {
                throw TException(
                    "Unexpected TMap Value Type expected ${V.thriftType().toByte()} actual ${valueType.toByte()} size ${size}")
            }
            for (_ in 0..size) {
                let key = K.read(proto)
                let value = V.read(proto)
                map.storage.add(key, value)
            }
        }

        proto.readMapEnd()
        map
    }

    /**
     * @brief Write the map to a Thrift protocol
     * @param proto Target protocol to write to
     */
    public func write(proto: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        proto.writeMapBegin(K.thriftType(), V.thriftType(), Int32(size))
        for ((k, v) in storage) {
            k.write(proto)
            v.write(proto)
        }
        proto.writeMapEnd()
    }

    private let hashCombine: Int64 = -7046029254386353131

    /**
     * @brief Calculate hash code for the map
     * @return Hash code based on all key-value pairs in the map
     */
    @OverflowWrapping
    public func hashCode(): Int64 {
        if (storage.size == 0) {
            return 0
        }
        var acc: Int64 = 0

        // Has been stolen from hashable.cj: private func hashCombine(seed: Int64, hashV: Int64): Int64
        for ((k, v) in storage) {
            let kh = k.hashCode()
            let kv = v.hashCode()
            // Order-independent: XOR per-entry mixed hashes (key and value),
            // so the result does not depend on iteration order over the map.
            acc = acc ^ (kh + hashCombine + (kh << 6) + (kh >> 2))
            acc = acc ^ (kv + hashCombine + (kv << 6) + (kv >> 2))
        }
        acc
    }

    /**
     * @brief Check if two maps are equal
     * @param other The other map to compare with
     * @return True if the maps contain the same key-value pairs
     */
    public operator func ==(other: TMap<K, V>): Bool {
        storage == other.storage
    }

    /**
     * @brief Check if two maps are not equal
     * @param other The other map to compare with
     * @return True if the maps contain different key-value pairs
     */
    public operator func !=(other: TMap<K, V>): Bool {
        storage != other.storage
    }

    /**
     * @brief Compare this map with another map
     * @param that The other map to compare with
     * @return Ordering based on map size comparison
     */
    public func compare(that: TMap<K, V>): Ordering {
        if (size > that.size) {
            return Ordering.GT
        }
        if (size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }

    /**
     * @brief Get string representation of the map
     * @return String showing the map type and size
     */
    public func toString(): String {
        "TMap[size=${storage.size}]"
    }
}
