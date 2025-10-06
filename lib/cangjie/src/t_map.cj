package thrift4cj

import std.collection.HashMap

/**
 * @brief Thrift map implementation wrapping HashMap.
 * Provides serializable key-value mapping with type safety for Thrift protocol.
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
    public init(elements: Collection<(K, V)>) {
        storage = HashMap<K, V>(elements)
    }

    /**
     * @brief Create a map from an existing HashMap.
     * @param map the HashMap to initialize with
     */
    public init(map: HashMap<K, V>) {
        storage = map
    }

    public static func thriftType(): TType {
        TType.MAP
    }

    /**
     * Number of entries in the map.
     */
    public prop size: Int64 {
        get() {
            storage.size
        }
    }

    /**
     * Get the underlying HashMap storage.
     *
     * @return the internal HashMap storage
     */
    public func getStorage(): HashMap<K, V> {
        storage
    }

    /**
     * Get the value associated with a key.
     *
     * @return `Some(value)` if present, otherwise `None`
     */
    public func get(key: K): ?V {
        storage.get(key)
    }

    /**
     * Check if the map contains a key.
     */
    public func contains(key: K): Bool {
        storage.contains(key)
    }

    /**
     * Add a key-value pair.
     *
     * @return previous value as `?V` if the key existed, otherwise `None`
     */
    public func add(key: K, value: V): ?V {
        storage.add(key, value)
    }

    /**
     * Add all key-value pairs from a collection.
     * If duplicate keys exist, the last value wins.
     */
    public func add(all!: Collection<(K, V)>): Unit {
        storage.add(all: all)
    }

    /**
     * Remove a key if present.
     *
     * @return `Option.Some(value)` if the key existed, otherwise `Option.None`
     */
    public func remove(key: K): Option<V> {
        storage.remove(key)
    }

    /**
     * Remove all entries.
     */
    public func clear(): Unit {
        storage.clear()
    }

    /**
     * Iterator over `(key, value)` pairs.
     */
    public func iterator(): Iterator<(K, V)> {
        storage.iterator()
    }

    /**
     * Read a `TMap<K, V>` from a Thrift protocol.
     * Validates key/value thrift types when `size > 0`.
     *
     * @param proto protocol to read from
     * @throws TException if key or value thrift types mismatch `K`/`V`
     */
    public static func read(proto: TProtocol): TMap<K, V> {
        let (keyType, valueType, size) = proto.readMapBegin()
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
     * Write the map to a Thrift protocol.
     *
     * @param value map to write
     * @param proto target protocol
     */
    public func write(proto: TProtocol): Unit {
        proto.writeMapBegin(K.thriftType(), V.thriftType(), Int32(size))
        for ((k, v) in storage) {
            k.write(proto)
            v.write(proto)
        }
        proto.writeMapEnd()
    }

    private let hashCombine: Int64 = -7046029254386353131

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

    public operator func ==(other: TMap<K, V>): Bool {
        storage == other.storage
    }

    public operator func !=(other: TMap<K, V>): Bool {
        storage != other.storage
    }

    public func compare(that: TMap<K, V>): Ordering {
        if (size > that.size) {
            return Ordering.GT
        }
        if (size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }

    public func toString(): String {
        "TMap[size=${storage.size}]"
    }
}
