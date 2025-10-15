# Data

Binary data buffer that provides storage and manipulation for byte arrays. Implements TSerializable for Thrift serialization, Hashable for collection usage, and Comparable for sorting operations.

## Class Declaration

```cangjie
public open class Data <: TSerializable<Data> & Hashable & Comparable<Data>
```

## Constructors

### Empty Constructor

```cangjie
public init()
```

Creates an empty Data buffer.

### Size and Repeat Constructor

```cangjie
public init(size: Int64, repeat!: Byte)
```

Creates a Data buffer of specified size filled with a repeated byte value.

**Parameters:**
- `size: Int64` - the size of the buffer to create
- `repeat: Byte` - the byte value to fill the buffer with

### Size and Initializer Constructor

```cangjie
public init(size: Int64, initElement!: (Int64) -> Byte)
```

Creates a Data buffer initialized using a function.

**Parameters:**
- `size: Int64` - the size of the buffer to create
- `initElement: (Int64) -> Byte` - function that takes an index and returns the byte value for that position

### Array Constructor

```cangjie
public init(array: Array<Byte>)
```

Creates a Data buffer from an existing byte array.

**Parameters:**
- `array: Array<Byte>` - the byte array to wrap

### ArrayList Constructor

```cangjie
public init(list: ArrayList<Byte>)
```

Creates a Data buffer from an ArrayList of bytes.

**Parameters:**
- `list: ArrayList<Byte>` - the ArrayList of bytes to convert

### String Constructor

```cangjie
public init(str: String)
```

Creates a Data buffer from a UTF-8 string.

**Parameters:**
- `str: String` - the string to convert to bytes

## Properties

### `size: Int64`

Gets the size of the data buffer.

**Returns:**
- `Int64` - the number of bytes in the buffer

## Static Methods

### `thriftType(): TType`

Returns the Thrift type identifier for Data objects.

**Returns:**
- `TType` - the TType.STRING identifier used for binary data serialization

### `read(proto: TProtocol): Data`

Reads binary data from a Thrift protocol.

**Parameters:**
- `proto: TProtocol` - the protocol to read from

**Returns:**
- `Data` - a new Data object containing the read bytes

## Instance Methods

### Serialization

#### `write(proto: TProtocol): Unit`

Writes this Data object to a Thrift protocol.

**Parameters:**
- `proto: TProtocol` - the protocol to write to

### Storage Access

#### `getStorage(): Array<Byte>`

Gets the underlying storage array.

**Returns:**
- `Array<Byte>` - the internal byte array

### Index Access

#### `[](index: Int64): Byte`

Accesses a byte at the specified index.

**Parameters:**
- `index: Int64` - the index of the byte to access

**Returns:**
- `Byte` - the byte value at the given index

#### `[](index: Int64, value!: Byte): Unit`

Sets a byte value at the specified index.

**Parameters:**
- `index: Int64` - the index where to set the byte
- `value: Byte` - the byte value to set

#### `[](range: Range<Int64>): Data`

Creates a slice of the data buffer for the specified range.

**Parameters:**
- `range: Range<Int64>` - the range of indices to slice

**Returns:**
- `Data` - a new Data object containing the sliced bytes

### Iteration

#### `iterator(): Iterator<Byte>`

Creates an iterator over the bytes in this data buffer.

**Returns:**
- `Iterator<Byte>` - an iterator that yields each byte in sequence

### Concatenation

#### `concat(other: Data): Data`

Concatenates this data buffer with another Data object.

**Parameters:**
- `other: Data` - the Data object to concatenate with

**Returns:**
- `Data` - a new Data object containing the concatenated bytes

#### `concat(other: Array<Byte>): Data`

Concatenates this data buffer with a byte array.

**Parameters:**
- `other: Array<Byte>` - the byte array to concatenate with

**Returns:**
- `Data` - a new Data object containing the concatenated bytes

### Slicing and Copying

#### `slice(start: Int64, len: Int64): Data`

Creates a slice of the data buffer starting at the specified position.

**Parameters:**
- `start: Int64` - the starting index for the slice
- `len: Int64` - the length of the slice

**Returns:**
- `Data` - a new Data object containing the sliced bytes

#### `clone(): Data`

Creates a deep copy of this data buffer.

**Returns:**
- `Data` - a new Data object with identical content

#### `copyTo(dst: Data, srcStart: Int64, dstStart: Int64, copyLen: Int64): Unit`

Copies a portion of this data buffer to another data buffer.

**Parameters:**
- `dst: Data` - the destination Data object to copy to
- `srcStart: Int64` - the starting index in the source buffer
- `dstStart: Int64` - the starting index in the destination buffer
- `copyLen: Int64` - the number of bytes to copy

### Conversion

#### `toArray(): Array<Byte>`

Converts this Data object to a byte array.

**Returns:**
- `Array<Byte>` - the underlying byte array

### Comparison

#### `==(other: Data): Bool`

Compares this Data object with another for equality.

**Parameters:**
- `other: Data` - the Data object to compare with

**Returns:**
- `Bool` - true if both objects contain identical bytes, false otherwise

#### `!=(other: Data): Bool`

Compares this Data object with another for inequality.

**Parameters:**
- `other: Data` - the Data object to compare with

**Returns:**
- `Bool` - true if the objects contain different bytes, false otherwise

#### `compare(that: Data): Ordering`

Compares this Data object with another for ordering.

**Parameters:**
- `that: Data` - the Data object to compare with

**Returns:**
- `Ordering` - ordering result (LT, EQ, or GT) based on size comparison

### Hashing

#### `hashCode(): Int64`

Computes a hash code for this Data object.

**Returns:**
- `Int64` - a hash code based on the content of the data buffer

## Extensions

### Array<Byte> Extensions

#### `toData(): Data`

Converts this byte array to a Data object.

**Returns:**
- `Data` - a new Data object wrapping this array

### String Extensions

#### `toData(): Data`

Converts this string to a Data object using UTF-8 encoding.

**Returns:**
- `Data` - a new Data object containing the UTF-8 bytes of this string

#### `fromUtf8(data: Data): String`

Creates a string from UTF-8 encoded data.

**Parameters:**
- `data: Data` - the Data object containing UTF-8 encoded bytes

**Returns:**
- `String` - a new string decoded from the UTF-8 data
