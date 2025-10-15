# TSet

Thrift set implementation wrapping HashSet. Provides serializable set operations with type safety for Thrift protocol. Implements TSerializable, Hashable, and Comparable interfaces for full Thrift compatibility and standard collection operations.

## Class Declaration

```cangjie
public class TSet<E> <: TSerializable<TSet<E>> & Hashable & Comparable<TSet<E>> 
    where E <: TSerializable<E> & Hashable & Equatable<E>
```

## Type Parameters

- `E` - the type of elements stored in the set, must implement TSerializable, Hashable, and Equatable

## Constructors

### Default Constructor

```cangjie
public init()
```

Create an empty set with default capacity.

### Capacity Constructor

```cangjie
public init(capacity: Int64)
```

Create an empty set with a specified initial capacity.

**Parameters:**
- `capacity: Int64` - initial storage capacity

### Collection Constructor

```cangjie
public init(elements: Collection<E>)
```

Create a set from a collection. Duplicate elements are ignored according to set semantics.

**Parameters:**
- `elements: Collection<E>` - initial elements to insert

### HashSet Constructor

```cangjie
public init(set: HashSet<E>)
```

Create a set from an existing HashSet.

**Parameters:**
- `set: HashSet<E>` - the HashSet to initialize with

## Properties

### `size: Int64`

Number of elements in the set.

**Returns:**
- `Int64` - the number of elements currently stored in the set

## Methods

### Collection Operations

#### `contains(element: E): Bool`

Check if the set contains an element.

**Parameters:**
- `element: E` - the element to search for

**Returns:**
- `Bool` - true if the element is present in the set, false otherwise

#### `add(element: E): Bool`

Add an element to the set.

**Parameters:**
- `element: E` - the element to add

**Returns:**
- `Bool` - true if the element was not present and was added, false otherwise

#### `add(all!: Collection<E>): Unit`

Add all elements from a collection to the set.

**Parameters:**
- `all: Collection<E>` - collection of elements to add

#### `remove(element: E): Bool`

Remove an element from the set.

**Parameters:**
- `element: E` - the element to remove

**Returns:**
- `Bool` - true if the element existed and was removed, false otherwise

#### `clear(): Unit`

Remove all elements from the set.

#### `iterator(): Iterator<E>`

Get an iterator over elements in the set.

**Returns:**
- `Iterator<E>` - iterator over all elements in the set

#### `getStorage(): HashSet<E>`

Get the underlying HashSet storage.

**Returns:**
- `HashSet<E>` - the internal HashSet storage

### Serialization

#### `static func thriftType(): TType`

Get the Thrift type for this set.

**Returns:**
- `TType` - TType.SET

#### `static func read(proto: TProtocol): TSet<E>`

Read a TSet from a Thrift protocol. Validates element thrift type against E.

**Parameters:**
- `proto: TProtocol` - protocol to read from

**Returns:**
- `TSet<E>` - new TSet instance with elements read from the protocol

**Throws:**
- `TException` - if the element thrift type mismatches E

#### `write(proto: TProtocol): Unit`

Write the set to a Thrift protocol.

**Parameters:**
- `proto: TProtocol` - target protocol to write to

### Comparison and Hashing

#### `hashCode(): Int64`

Calculate hash code for the set. Uses order-independent XOR accumulation so the hash does not depend on iteration order.

**Returns:**
- `Int64` - hash code for the set

#### `operator func ==(other: TSet<E>): Bool`

Check if two sets are equal.

**Parameters:**
- `other: TSet<E>` - the other set to compare with

**Returns:**
- `Bool` - true if the sets contain the same elements, false otherwise

#### `operator func !=(other: TSet<E>): Bool`

Check if two sets are not equal.

**Parameters:**
- `other: TSet<E>` - the other set to compare with

**Returns:**
- `Bool` - true if the sets contain different elements, false otherwise

#### `compare(that: TSet<E>): Ordering`

Compare two sets for ordering based on size.

**Parameters:**
- `that: TSet<E>` - the other set to compare with

**Returns:**
- `Ordering` - GT if this is larger, LT if smaller, EQ if equal

#### `toString(): String`

Get string representation of the set.

**Returns:**
- `String` - string representation showing the set size

## Usage Examples

### Basic Set Operations

```cangjie
// Create empty set
let set = TSet<Int32>()

// Add elements
set.add(1)
set.add(2)
set.add(3)
set.add(2)  // Ignored (duplicate)

println("Size: ${set.size}")  // Size: 3

// Check membership
if (set.contains(2)) {
    println("Set contains 2")
}

// Remove element
set.remove(2)

// Iterate
for (element in set) {
    println(element)
}

// Clear
set.clear()
```

### Creating Sets

```cangjie
// From default constructor
let set1 = TSet<String>()

// With capacity
let set2 = TSet<String>(100)

// From collection
let list = ArrayList<Int32>([1, 2, 3, 2, 1])
let set3 = TSet<Int32>(list)
println("Size: ${set3.size}")  // Size: 3 (duplicates removed)

// From existing HashSet
let hashSet = HashSet<String>()
hashSet.add("apple")
hashSet.add("banana")
let set4 = TSet<String>(hashSet)
```

### Serialization

```cangjie
// Write set
let set = TSet<Int32>()
set.add(10)
set.add(20)
set.add(30)

let protocol = TBinaryProtocol(transport)
set.write(protocol)

// Read set
let readSet = TSet<Int32>.read(protocol)
println("Size: ${readSet.size}")  // Size: 3
```

### With Custom Types

```cangjie
// Custom struct implementing required interfaces
public class Point <: TSerializable<Point> & Hashable & Equatable<Point> {
    public let x: Int32
    public let y: Int32
    
    public init(x: Int32, y: Int32) {
        this.x = x
        this.y = y
    }
    
    public static func thriftType(): TType {
        TType.STRUCT
    }
    
    public static func read(proto: TProtocol): Point {
        // Read implementation
    }
    
    public func write(proto: TProtocol): Unit {
        // Write implementation
    }
    
    public func hashCode(): Int64 {
        Int64(x) * 31 + Int64(y)
    }
    
    public operator func ==(other: Point): Bool {
        this.x == other.x && this.y == other.y
    }
}

// Use in TSet
let points = TSet<Point>()
points.add(Point(1, 2))
points.add(Point(3, 4))
points.add(Point(1, 2))  // Duplicate, ignored

println("Unique points: ${points.size}")  // 2
```

### Set Operations Pattern

```cangjie
// Union
func union<E>(set1: TSet<E>, set2: TSet<E>): TSet<E> 
    where E <: TSerializable<E> & Hashable & Equatable<E> {
    let result = TSet<E>()
    for (e in set1) {
        result.add(e)
    }
    for (e in set2) {
        result.add(e)
    }
    return result
}

// Intersection
func intersection<E>(set1: TSet<E>, set2: TSet<E>): TSet<E>
    where E <: TSerializable<E> & Hashable & Equatable<E> {
    let result = TSet<E>()
    for (e in set1) {
        if (set2.contains(e)) {
            result.add(e)
        }
    }
    return result
}

// Usage
let s1 = TSet<Int32>([1, 2, 3])
let s2 = TSet<Int32>([2, 3, 4])

let u = union(s1, s2)        // {1, 2, 3, 4}
let i = intersection(s1, s2)  // {2, 3}
```

### In Thrift Struct

```cangjie
public class User <: TSerializable<User> {
    public let id: Int32
    public let tags: TSet<String>
    
    public init(id: Int32, tags: TSet<String>) {
        this.id = id
        this.tags = tags
    }
    
    public static func read(proto: TProtocol): User {
        proto.readStructBegin()
        
        var id: ?Int32 = None
        var tags: ?TSet<String> = None
        
        while (true) {
            let field = proto.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            
            match (field.fieldId) {
                case 1 => id = proto.readInt32()
                case 2 => tags = TSet.read(proto)
                case _ => TProtocolUtil.skip(proto, field.fieldType)
            }
            proto.readFieldEnd()
        }
        
        proto.readStructEnd()
        return User(id.getOrThrow(), tags.getOrThrow())
    }
    
    public func write(proto: TProtocol): Unit {
        proto.writeStructBegin("User")
        proto.writeFieldInt32(1, "id", this.id)
        
        proto.writeFieldBegin(TField("tags", TType.SET, 2))
        this.tags.write(proto)
        proto.writeFieldEnd()
        
        proto.writeFieldStop()
        proto.writeStructEnd()
    }
}
```

## Comparison Semantics

```cangjie
let set1 = TSet<Int32>([1, 2, 3])
let set2 = TSet<Int32>([4, 5])
let set3 = TSet<Int32>([1, 2, 3])

// Equality (content-based)
println(set1 == set3)  // true
println(set1 == set2)  // false

// Comparison (size-based)
println(set1.compare(set2))  // GT (3 > 2)
println(set2.compare(set1))  // LT (2 < 3)
println(set1.compare(set3))  // EQ (3 == 3)
```

## Hash Code Implementation

The hash code is order-independent:

```cangjie
let set1 = TSet<Int32>()
set1.add(1)
set1.add(2)
set1.add(3)

let set2 = TSet<Int32>()
set2.add(3)
set2.add(1)
set2.add(2)

// Same hash despite different insertion order
println(set1.hashCode() == set2.hashCode())  // true
```

## Type Validation

```cangjie
// Reading validates element type
let protocol = TBinaryProtocol(transport)

try {
    // If protocol contains SET<STRING> but we try to read as SET<INT32>
    let set = TSet<Int32>.read(protocol)
} catch (e: TException) {
    println("Type mismatch: ${e.message}")
}
```

## Performance Considerations

- **O(1)** average time for add, remove, contains
- **O(n)** time for iteration and serialization
- **O(n)** space complexity
- Hash code computation is O(n)
- Set operations (union, intersection) are O(n+m)
- Duplicate detection is automatic and efficient

## Iteration Order

```cangjie
// Set iteration order is not guaranteed
let set = TSet<Int32>([3, 1, 2])

for (element in set) {
    println(element)  // Order may vary
}
```

## Best Practices

1. **Ensure proper hashCode()** implementation for custom types
2. **Implement Equatable correctly** for membership testing
3. **Use capacity constructor** for large sets (avoid resizing)
4. **Don't rely on iteration order** - sets are unordered
5. **Check contains() before add()** if you need to know if element existed
6. **Use add(all:)** for bulk operations
7. **Clear instead of creating new** for reuse

## Thread Safety

- TSet is not thread-safe
- Don't share across threads without synchronization
- Create separate instances per thread or use locks

```cangjie
// Not thread-safe
let set = TSet<Int32>()
spawn { set.add(1) }  // ✗ Race condition
spawn { set.add(2) }  // ✗ Race condition

// Thread-safe options:
// 1. Separate sets per thread
// 2. Synchronize access
// 3. Use concurrent collection wrapper
```

## Common Patterns

### Unique Tags

```cangjie
let tags = TSet<String>()
tags.add("important")
tags.add("urgent")
tags.add("important")  // Ignored

println("Tags: ${tags.size}")  // 2
```

### Membership Testing

```cangjie
let allowedIds = TSet<Int32>([100, 200, 300])

func isAllowed(id: Int32): Bool {
    allowedIds.contains(id)
}
```

### Deduplication

```cangjie
func deduplicate<E>(list: Collection<E>): TSet<E>
    where E <: TSerializable<E> & Hashable & Equatable<E> {
    TSet<E>(list)
}

let list = [1, 2, 2, 3, 3, 3, 4]
let unique = deduplicate(list)
println("Unique: ${unique.size}")  // 4
```

## Notes

- Wraps standard library HashSet for storage
- Implements full Thrift serialization protocol
- Set semantics: no duplicates, unordered
- Hash code is order-independent (XOR-based)
- Comparison is size-based only
- Type validation during deserialization
- Requires elements to be Hashable and Equatable
- Empty set hash code is 0
- Supports all standard set operations
- Compatible with any TProtocol implementation
- Can be nested in other Thrift collections
- toString() shows only size, not elements

