# ReusableData

Binary data buffer which could be extended in size and reused. This class provides a resizable binary data buffer that implements the Data interface. It uses an ArrayList internally for efficient memory management and allows for dynamic resizing while maintaining data integrity.

## Class Declaration

```cangjie
public class ReusableData <: Data
```

## Constructors

### Initial Capacity Constructor

```cangjie
public init(initialCapacity: Int64)
```

Constructs a ReusableData with specified initial capacity.

**Parameters:**
- `initialCapacity: Int64` - the initial capacity of the buffer

### Size and Repeat Constructor

```cangjie
public init(size: Int64, repeat!: Byte)
```

Constructs a ReusableData with specified size filled with a repeated value.

**Parameters:**
- `size: Int64` - the size of the buffer
- `repeat: Byte` - the byte value to fill the buffer with

### Size and Initializer Constructor

```cangjie
public init(size: Int64, initElement!: (Int64) -> Byte)
```

Constructs a ReusableData with specified size using an initializer function.

**Parameters:**
- `size: Int64` - the size of the buffer
- `initElement: (Int64) -> Byte` - function that provides the initial value for each index

### Protected Array Constructor

```cangjie
protected init(arrayData: Array<Byte>)
```

Constructs a ReusableData from an existing byte array. This constructor is protected and used internally.

**Parameters:**
- `arrayData: Array<Byte>` - the byte array to initialize from

## Properties

### `buffer: ArrayList<Byte>`

Gets the underlying ArrayList buffer.

**Returns:**
- `ArrayList<Byte>` - the ArrayList containing the binary data

### `size: Int64` (override)

Gets the size of the data buffer.

**Returns:**
- `Int64` - the number of bytes in the buffer

## Instance Methods

### Index Access

#### `[](index: Int64): Byte` (override)

Gets a byte at the specified index.

**Parameters:**
- `index: Int64` - the index to access

**Returns:**
- `Byte` - the byte at the specified index

#### `[](index: Int64, value!: Byte): Unit` (override)

Sets a byte at the specified index.

**Parameters:**
- `index: Int64` - the index to set
- `value: Byte` - the byte value to set

#### `[](range: Range<Int64>): Data` (override)

Gets a slice of data as a new ReusableData instance.

**Parameters:**
- `range: Range<Int64>` - the range of indices to slice

**Returns:**
- `Data` - a new ReusableData containing the sliced data

### Iteration

#### `iterator(): Iterator<Byte>` (override)

Returns an iterator over the bytes in the buffer.

**Returns:**
- `Iterator<Byte>` - an iterator for the data

### Concatenation

#### `concat(other: Data): Data` (override)

Concatenates this data with another Data object.

**Parameters:**
- `other: Data` - the other Data to concatenate with

**Returns:**
- `Data` - a new ReusableData containing the concatenated data

#### `concat(other: Array<Byte>): Data` (override)

Concatenates this data with a byte array.

**Parameters:**
- `other: Array<Byte>` - the byte array to concatenate with

**Returns:**
- `Data` - a new ReusableData containing the concatenated data

### Slicing and Copying

#### `slice(start: Int64, len: Int64): Data` (override)

Creates a slice of the data.

**Parameters:**
- `start: Int64` - the starting index of the slice
- `len: Int64` - the length of the slice

**Returns:**
- `Data` - a new ReusableData containing the sliced data

#### `clone(): Data` (override)

Creates a deep copy of this data.

**Returns:**
- `Data` - a new ReusableData with a copy of the data

#### `copyTo(dst: Data, srcStart: Int64, dstStart: Int64, copyLen: Int64): Unit` (override)

Copies data from this buffer to another Data object.

**Parameters:**
- `dst: Data` - the destination Data object
- `srcStart: Int64` - the starting index in this buffer
- `dstStart: Int64` - the starting index in the destination
- `copyLen: Int64` - the number of bytes to copy

### Conversion

#### `toArray(): Array<Byte>` (override)

Converts the data to a byte array.

**Returns:**
- `Array<Byte>` - a byte array containing the data

### Comparison

#### `==(other: Data): Bool` (override)

Compares this ReusableData with another Data object for equality.

**Parameters:**
- `other: Data` - the other Data object to compare with

**Returns:**
- `Bool` - true if both objects are ReusableData with equal content, false otherwise

