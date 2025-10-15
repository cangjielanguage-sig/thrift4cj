# TMap

Thrift map implementation wrapping HashMap. Provides serializable key-value mapping with type safety for Thrift protocol. This generic map class supports all Thrift serializable key and value types and implements standard collection interfaces for interoperability.

## Class Declaration

```cangjie
public class TMap<K, V> <: TSerializable<TMap<K, V>> & Hashable & Comparable<TMap<K, V>> 
where K <: TSerializable<K> & Hashable & Equatable<K>,
      V <: TSerializable<V> & Hashable & Equatable<V>
```

**Type Parameters:**
- `K` - the key type that must be serializable, hashable, and equatable
- `V` - the value type that must be serializable, hashable, and equatable

## Constructors

### Default Constructor

```cangjie
public init()
```

Create an empty map with default capacity.

### Capacity Constructor

```cangjie
public init(capacity: Int64)
```

Create an empty map with a specified initial capacity.

**Parameters:**
- `capacity: Int64` - initial storage capacity

### Collection Constructor

```cangjie
public init(elements: Collection<(K, V)>)
```

Create a map from a collection of (key, value) pairs. If duplicate keys exist, the last value wins.

**Parameters:**
- `elements: Collection<(K, V)>` - initial pairs to insert

### HashMap Constructor

```cangjie
public init(map: HashMap<K, V>)
```

Create a map from an existing HashMap.

**Parameters:**
- `map: HashMap<K, V>` - the HashMap to initialize with

## Properties

### `size: Int64`

Number of entries in the map.

**Returns:**
- `Int64` - the size of the map

## Static Methods

### `thriftType(): TType`

Returns the Thrift type identifier for maps.

**Returns:**
- `TType` - TType.MAP

### `read(proto: TProtocol): TMap<K, V>`

Read a TMap<K, V> from a Thrift protocol. Validates key/value thrift types when size > 0.

**Parameters:**
- `proto: TProtocol` - protocol to read from

**Returns:**
- `TMap<K, V>` - a new TMap containing the read key-value pairs

**Throws:**
- `TException` - if key or value thrift types mismatch K/V

## Instance Methods

### Key-Value Operations

#### `get(key: K): ?V`

Get the value associated with a key.

**Parameters:**
- `key: K` - the key to look up

**Returns:**
- `?V` - Some(value) if present, otherwise None

#### `contains(key: K): Bool`

Check if the map contains a key.

**Parameters:**
- `key: K` - the key to search for

**Returns:**
- `Bool` - true if the key is present, false otherwise

#### `add(key: K, value: V): ?V`

Add a key-value pair.

**Parameters:**
- `key: K` - the key to add
- `value: V` - the value to associate with the key

**Returns:**
- `?V` - previous value if the key existed, otherwise None

#### `add(all: Collection<(K, V)>): Unit`

Add all key-value pairs from a collection. If duplicate keys exist, the last value wins.

**Parameters:**
- `all: Collection<(K, V)>` - the collection of key-value pairs to add

#### `remove(key: K): Option<V>`

Remove a key if present.

**Parameters:**
- `key: K` - the key to remove

**Returns:**
- `Option<V>` - Option.Some(value) if the key existed, otherwise Option.None

#### `clear(): Unit`

Remove all entries.

### Serialization

#### `write(proto: TProtocol): Unit`

Write the map to a Thrift protocol.

**Parameters:**
- `proto: TProtocol` - target protocol to write to

### Storage Access

#### `getStorage(): HashMap<K, V>`

Get the underlying HashMap storage.

**Returns:**
- `HashMap<K, V>` - the internal HashMap storage

### Iteration

#### `iterator(): Iterator<(K, V)>`

Get an iterator over (key, value) pairs.

**Returns:**
- `Iterator<(K, V)>` - iterator for traversing the map entries

### Comparison and Hashing

#### `==(other: TMap<K, V>): Bool`

Check if two maps are equal.

**Parameters:**
- `other: TMap<K, V>` - the other map to compare with

**Returns:**
- `Bool` - true if the maps contain the same key-value pairs

#### `!=(other: TMap<K, V>): Bool`

Check if two maps are not equal.

**Parameters:**
- `other: TMap<K, V>` - the other map to compare with

**Returns:**
- `Bool` - true if the maps contain different key-value pairs

#### `compare(that: TMap<K, V>): Ordering`

Compare this map with another map.

**Parameters:**
- `that: TMap<K, V>` - the other map to compare with

**Returns:**
- `Ordering` - ordering based on map size comparison

#### `hashCode(): Int64`

Calculate hash code for the map.

**Returns:**
- `Int64` - hash code based on all key-value pairs in the map

### String Representation

#### `toString(): String`

Get string representation of the map.

**Returns:**
- `String` - string showing the map type and size

## Usage Example

```cangjie
// Create an empty map
let map1 = TMap<Int32, String>()

// Add key-value pairs
map1.add(1, "one")
map1.add(2, "two")
map1.add(3, "three")

// Create with initial capacity
let map2 = TMap<String, Int32>(capacity: 100)

// Create from collection of pairs
let pairs = [(10, "ten"), (20, "twenty"), (30, "thirty")]
let map3 = TMap<Int32, String>(elements: pairs)

// Get value by key
match (map1.get(1)) {
    case Some(value) => println("Found: ${value}")
    case None => println("Not found")
}

// Check if key exists
if (map1.contains(2)) {
    println("Key 2 exists")
}

// Add multiple pairs
let morePairs = [(4, "four"), (5, "five")]
map1.add(all: morePairs)

// Remove a key
match (map1.remove(3)) {
    case Some(removedValue) => println("Removed: ${removedValue}")
    case None => println("Key not found")
}

// Iterate over entries
for ((key, value) in map1.iterator()) {
    println("${key} -> ${value}")
}

// Get size
println("Size: ${map1.size}")

// Compare maps
if (map1 == map3) {
    println("Maps are equal")
}

// Clear map
map1.clear()

// Serialize/Deserialize with Thrift
let protocol: TProtocol = TBinaryProtocol(transport)
map1.write(protocol)

let readMap = TMap<Int32, String>.read(protocol)
```

## Type Constraints

Both key type `K` and value type `V` must satisfy:
- `TSerializable<T>` - for Thrift serialization
- `Hashable` - for hash-based storage and hash code calculation
- `Equatable<T>` - for key comparison and equality

Common compatible types:
- Primitive types: `Int8`, `Int16`, `Int32`, `Int64`, `Bool`, `Float64`
- `String`
- `Data`
- `UUID`
- Other Thrift types: `TList<T>`, `TSet<T>`, `TMap<K,V>`
- Custom structs implementing required interfaces

## Duplicate Key Handling

When adding key-value pairs:
- If key already exists, the old value is replaced
- `add(key, value)` returns the previous value (if any)
- Last value wins in collection-based initialization

## Equality Semantics

Two maps are equal if:
1. They have the same size
2. Every key in one map exists in the other with the same value
3. Key-value pairs match exactly
4. Iteration order is **not** considered

## Comparison Semantics

Maps are compared by size only:
- Larger size = GT (Greater Than)
- Smaller size = LT (Less Than)
- Same size = EQ (Equal)

Note: Key-value content is not compared, only the count.

## Hash Code Calculation

Hash code is order-independent and computed by:
1. For each key-value pair, compute combined hash
2. XOR all combined hashes together
3. Ensures same content produces same hash regardless of iteration order

## Performance Characteristics

- **Get**: O(1) average, O(n) worst case
- **Contains**: O(1) average, O(n) worst case
- **Add**: O(1) average, O(n) worst case
- **Remove**: O(1) average, O(n) worst case
- **Clear**: O(1)
- **Iterator**: O(1) to create, O(n) to traverse
- **Equality**: O(n) check all entries
- **Hash Code**: O(n) iterate all entries

## Notes

- Backed by `HashMap<K, V>` for efficient operations
- Iteration order is not guaranteed (hash-based storage)
- Thread-safety: Not thread-safe; external synchronization required
- Null keys/values: Not supported (type system ensures non-null)
- Dynamic sizing: Automatically grows as entries are added
- Hash code is order-independent (using XOR)

