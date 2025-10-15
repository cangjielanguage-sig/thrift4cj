# TList

Thrift list implementation wrapping ArrayList. Provides serializable list operations with type safety for Thrift protocol. This generic list class supports all Thrift serializable element types and implements standard collection interfaces for interoperability.

## Class Declaration

```cangjie
public class TList<E> <: TSerializable<TList<E>> & Hashable & Comparable<TList<E>> 
where E <: TSerializable<E> & Hashable & Equatable<E>
```

**Type Parameters:**
- `E` - the element type that must be serializable, hashable, and equatable

## Constructors

### Default Constructor

```cangjie
public init()
```

Create an empty list with default capacity.

### Capacity Constructor

```cangjie
public init(capacity: Int64)
```

Create an empty list with specified initial capacity.

**Parameters:**
- `capacity: Int64` - the initial capacity of the underlying storage

### Collection Constructor

```cangjie
public init(elements: Collection<E>)
```

Create a list from a collection of elements.

**Parameters:**
- `elements: Collection<E>` - the collection of elements to initialize with

### ArrayList Constructor

```cangjie
public init(list: ArrayList<E>)
```

Create a list from an existing ArrayList.

**Parameters:**
- `list: ArrayList<E>` - the ArrayList to initialize with

## Properties

### `size: Int64`

Get the number of elements in the list.

**Returns:**
- `Int64` - the size of the list

## Static Methods

### `thriftType(): TType`

Returns the Thrift type identifier for lists.

**Returns:**
- `TType` - TType.LIST

### `read(proto: TProtocol): TList<E>`

Read a list from a Thrift protocol.

**Parameters:**
- `proto: TProtocol` - the Thrift protocol to read from

**Returns:**
- `TList<E>` - a new TList containing the read elements

**Throws:**
- `TException` - if the element type mismatches `E`

## Instance Methods

### Element Operations

#### `contains(element: E): Bool`

Check if the list contains a specific element.

**Parameters:**
- `element: E` - the element to search for

**Returns:**
- `Bool` - true if the element is found, false otherwise

#### `add(element: E): Unit`

Add an element to the end of the list.

**Parameters:**
- `element: E` - the element to add

#### `add(all: Collection<E>): Unit`

Add all elements from a collection to the end of the list.

**Parameters:**
- `all: Collection<E>` - the collection of elements to add

#### `clear(): Unit`

Clear all elements from the list.

### Serialization

#### `write(proto: TProtocol): Unit`

Write the list to a Thrift protocol.

**Parameters:**
- `proto: TProtocol` - the Thrift protocol to write to

### Storage Access

#### `getStorage(): ArrayList<E>`

Get the underlying ArrayList storage.

**Returns:**
- `ArrayList<E>` - the internal ArrayList storage

### Iteration

#### `iterator(): Iterator<E>`

Get an iterator over the list elements.

**Returns:**
- `Iterator<E>` - iterator for traversing the list elements

### Comparison and Hashing

#### `==(other: TList<E>): Bool`

Check if two lists are equal.

**Parameters:**
- `other: TList<E>` - the other list to compare with

**Returns:**
- `Bool` - true if the lists contain the same elements in the same order

#### `!=(other: TList<E>): Bool`

Check if two lists are not equal.

**Parameters:**
- `other: TList<E>` - the other list to compare with

**Returns:**
- `Bool` - true if the lists contain different elements or different order

#### `compare(that: TList<E>): Ordering`

Compare this list with another list.

**Parameters:**
- `that: TList<E>` - the other list to compare with

**Returns:**
- `Ordering` - ordering based on list size comparison

#### `hashCode(): Int64`

Calculate hash code for the list.

**Returns:**
- `Int64` - hash code based on all elements in the list

### String Representation

#### `toString(): String`

Get string representation of the list.

**Returns:**
- `String` - string showing the list type and size

## Usage Example

```cangjie
// Create an empty list of integers
let list1 = TList<Int32>()

// Add elements
list1.add(1)
list1.add(2)
list1.add(3)

// Create with initial capacity
let list2 = TList<String>(capacity: 100)

// Create from collection
let collection = [10, 20, 30]
let list3 = TList<Int32>(elements: collection)

// Check if contains element
if (list1.contains(2)) {
    println("Found 2")
}

// Add multiple elements
let moreElements = [4, 5, 6]
list1.add(all: moreElements)

// Iterate over elements
for (element in list1.iterator()) {
    println(element)
}

// Get size
println("Size: ${list1.size}")

// Compare lists
if (list1 == list3) {
    println("Lists are equal")
}

// Clear list
list1.clear()

// Serialize/Deserialize with Thrift
let protocol: TProtocol = TBinaryProtocol(transport)
list1.write(protocol)

let readList = TList<Int32>.read(protocol)
```

## Type Constraints

Element type `E` must satisfy:
- `TSerializable<E>` - for Thrift serialization
- `Hashable` - for hash code calculation
- `Equatable<E>` - for element comparison and equality

Common compatible types:
- Primitive types: `Int8`, `Int16`, `Int32`, `Int64`, `Bool`, `Float64`
- `String`
- `Data`
- `UUID`
- Other Thrift types: `TList<T>`, `TSet<T>`, `TMap<K,V>`
- Custom structs implementing required interfaces

## Equality Semantics

Two lists are equal if:
1. They have the same size
2. Elements at corresponding positions are equal
3. Element order matters

## Comparison Semantics

Lists are compared by size only:
- Larger size = GT (Greater Than)
- Smaller size = LT (Less Than)
- Same size = EQ (Equal)

Note: Element values are not compared, only the count.

## Hash Code Calculation

Hash code is computed by XOR-ing hash codes of all elements, providing:
- Consistent hashing for same content
- Order-independent contribution (due to XOR)
- Collision resistance

## Performance Characteristics

- **Add**: O(1) amortized (ArrayList backed)
- **Contains**: O(n) linear search
- **Iterator**: O(1) to create, O(n) to traverse
- **Clear**: O(1)
- **Equality**: O(n) element-by-element comparison
- **Hash Code**: O(n) iterate all elements

## Notes

- Lists preserve insertion order
- Backed by `ArrayList<E>` for efficient operations
- Thread-safety: Not thread-safe; external synchronization required
- Null elements: Not supported (type system ensures non-null)
- Dynamic sizing: Automatically grows as elements are added

