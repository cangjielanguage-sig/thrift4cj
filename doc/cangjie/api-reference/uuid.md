# UUID

Universally Unique Identifier (UUID) implementation. Provides generation, parsing, and comparison of UUIDs. Implements standard UUID format: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`.

## Class Declaration

```cangjie
public class UUID <: Hashable & Comparable<UUID> & ToString
```

## Constructors

### Random UUID Constructor

```cangjie
public init()
```

Creates a new random UUID. Generates a random 128-bit UUID using system randomness.

### Bytes Constructor

```cangjie
public init(bytes: Data)
```

Creates a UUID from raw byte data.

**Parameters:**
- `bytes: Data` - the 16-byte data representing the UUID

### String Constructor

```cangjie
public init(uuidString: String)
```

Creates a UUID by parsing a standard UUID string.

**Parameters:**
- `uuidString: String` - the UUID string in format `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`

## Methods

### Comparison Operators

#### `operator func ==(other: UUID): Bool`

Compares this UUID with another for equality.

**Parameters:**
- `other: UUID` - the UUID to compare with

**Returns:**
- `Bool` - true if both UUIDs have identical byte representations

#### `operator func !=(other: UUID): Bool`

Compares this UUID with another for inequality.

**Parameters:**
- `other: UUID` - the UUID to compare with

**Returns:**
- `Bool` - true if the UUIDs have different byte representations

### Hash and Ordering

#### `hashCode(): Int64`

Computes a hash code for this UUID.

**Returns:**
- `Int64` - a hash code based on the UUID's byte content

#### `compare(that: UUID): Ordering`

Compares this UUID with another for ordering.

**Parameters:**
- `that: UUID` - the UUID to compare with

**Returns:**
- `Ordering` - ordering result (LT, EQ, or GT) based on byte comparison

### Data Access

#### `getBytes(): Data`

Gets the raw byte data of this UUID.

**Returns:**
- `Data` - the 16-byte Data object representing this UUID

#### `toString(): String`

Converts this UUID to its standard string representation.

**Returns:**
- `String` - a string in format `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`

## UUID Format

Standard UUID format with 5 groups:
- 8 hex digits
- 4 hex digits
- 4 hex digits
- 4 hex digits
- 12 hex digits

Example: `550e8400-e29b-41d4-a716-446655440000`

## Usage Examples

### Generate Random UUID

```cangjie
// Create new random UUID
let uuid = UUID()
println("Generated UUID: ${uuid}")
// Output: 550e8400-e29b-41d4-a716-446655440000

// Get bytes
let bytes = uuid.getBytes()
println("UUID bytes: ${bytes.size}")  // 16
```

### Parse UUID from String

```cangjie
// Parse from string
let uuid1 = UUID("550e8400-e29b-41d4-a716-446655440000")
println("Parsed UUID: ${uuid1}")

// Also works without hyphens (internally normalized)
let uuid2 = UUID("550e8400e29b41d4a716446655440000")
```

### Create from Bytes

```cangjie
// Create from specific byte array
let bytes = Data(16, repeat: 0)
bytes[0] = 0x12
bytes[1] = 0x34
// ... set other bytes

let uuid = UUID(bytes)
println("UUID from bytes: ${uuid}")
```

### Compare UUIDs

```cangjie
let uuid1 = UUID("550e8400-e29b-41d4-a716-446655440000")
let uuid2 = UUID("550e8400-e29b-41d4-a716-446655440000")
let uuid3 = UUID("6ba7b810-9dad-11d1-80b4-00c04fd430c8")

// Equality
if (uuid1 == uuid2) {
    println("UUIDs are equal")
}

// Inequality
if (uuid1 != uuid3) {
    println("UUIDs are different")
}

// Ordering
match (uuid1.compare(uuid3)) {
    case Ordering.LT => println("uuid1 < uuid3")
    case Ordering.GT => println("uuid1 > uuid3")
    case Ordering.EQ => println("uuid1 == uuid3")
}
```

### Using in Collections

```cangjie
// HashSet
let uuidSet = HashSet<UUID>()
uuidSet.add(UUID())
uuidSet.add(UUID())
println("UUID set size: ${uuidSet.size}")

// HashMap
let uuidMap = HashMap<UUID, String>()
let id1 = UUID()
let id2 = UUID()
uuidMap[id1] = "User 1"
uuidMap[id2] = "User 2"

if (let Some(name) <- uuidMap[id1]) {
    println("Found: ${name}")
}

// Sorting
let uuidList = ArrayList<UUID>([
    UUID("6ba7b810-9dad-11d1-80b4-00c04fd430c8"),
    UUID("550e8400-e29b-41d4-a716-446655440000"),
    UUID("f47ac10b-58cc-4372-a567-0e02b2c3d479")
])
uuidList.sort()
```

### With Thrift Serialization

```cangjie
// UUIDs implement TSerializable (via extension)
let uuid = UUID()

// Write to protocol
let transport = TMemoryBufferTransport()
let protocol = TBinaryProtocol(transport)
uuid.write(protocol)

// Read from protocol
let readUuid = UUID.read(protocol)
assert(uuid == readUuid)
```

### As Database Key

```cangjie
public class User {
    public let id: UUID
    public let name: String
    
    public init(name: String) {
        this.id = UUID()  // Generate unique ID
        this.name = name
    }
    
    public func getId(): String {
        id.toString()
    }
}

// Usage
let user = User("Alice")
println("User ID: ${user.getId()}")
// User ID: 550e8400-e29b-41d4-a716-446655440000
```

### UUID Validation

```cangjie
func isValidUUID(uuidString: String): Bool {
    try {
        let uuid = UUID(uuidString)
        return uuid.getBytes().size == 16
    } catch (e: Exception) {
        return false
    }
}

// Usage
println(isValidUUID("550e8400-e29b-41d4-a716-446655440000"))  // true
println(isValidUUID("invalid"))  // false
```

## String Format

```cangjie
let uuid = UUID()
let str = uuid.toString()

// Format: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
// Example: 550e8400-e29b-41d4-a716-446655440000

// Parts breakdown:
// 550e8400 - time_low (8 hex digits)
// e29b - time_mid (4 hex digits)
// 41d4 - time_hi_and_version (4 hex digits)
// a716 - clock_seq (4 hex digits)
// 446655440000 - node (12 hex digits)
```

## Byte Representation

```cangjie
let uuid = UUID("550e8400-e29b-41d4-a716-446655440000")
let bytes = uuid.getBytes()

// bytes[0..16] contains the UUID as 16 bytes
// bytes[0] = 0x55
// bytes[1] = 0x0e
// bytes[2] = 0x84
// bytes[3] = 0x00
// ...
```

## Error Handling

```cangjie
// Invalid byte size (not 16 bytes)
let invalidBytes = Data(8, repeat: 0)
let uuid1 = UUID(invalidBytes)
println(uuid1.toString())  // "" (empty string)

// Invalid string format
let uuid2 = UUID("not-a-valid-uuid")
println(uuid2.toString())  // "" (empty string)

// Check if UUID is valid
func isValidUUID(uuid: UUID): Bool {
    uuid.getBytes().size == 16
}
```

## Comparison Semantics

```cangjie
// UUIDs are compared byte-by-byte
let uuid1 = UUID("00000000-0000-0000-0000-000000000001")
let uuid2 = UUID("00000000-0000-0000-0000-000000000002")

assert(uuid1 < uuid2)
assert(uuid1.compare(uuid2) == Ordering.LT)

// Lexicographic byte comparison
let uuidA = UUID("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")
let uuidB = UUID("bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")

assert(uuidA < uuidB)
```

## Common Patterns

### Unique Identifiers

```cangjie
public class Document {
    public let id: UUID
    public let content: String
    
    public init(content: String) {
        this.id = UUID()
        this.content = content
    }
}

// Each document gets unique ID
let doc1 = Document("Hello")
let doc2 = Document("World")
assert(doc1.id != doc2.id)
```

### Request Tracking

```cangjie
public class Request {
    public let requestId: UUID
    public let timestamp: Int64
    
    public init() {
        this.requestId = UUID()
        this.timestamp = System.currentTimeMillis()
    }
}

// Track request through system
let request = Request()
logger.info("Processing request ${request.requestId}")
```

### Cache Keys

```cangjie
let cache = HashMap<UUID, CachedData>()

func cacheData(data: CachedData): UUID {
    let id = UUID()
    cache[id] = data
    return id
}

func getCachedData(id: UUID): ?CachedData {
    cache[id]
}
```

### Distributed Systems

```cangjie
// Generate unique IDs across distributed system
public class DistributedIdGenerator {
    public func generateId(): UUID {
        UUID()
    }
}

// No coordination needed - globally unique
let node1Id = UUID()
let node2Id = UUID()
assert(node1Id != node2Id)  // Extremely unlikely collision
```

## Best Practices

1. **Use for unique identifiers**: Primary keys, session IDs, request IDs
2. **Generate randomly**: Use default constructor for random UUIDs
3. **Parse from strings carefully**: Check for empty result
4. **Store as bytes**: More efficient than strings
5. **Use in HashMap**: UUIDs are hashable
6. **Compare directly**: Use == operator for equality
7. **Sort when needed**: UUIDs are comparable
8. **Validate input**: Check size after parsing

## Performance Considerations

- Random generation is fast but not instant
- String parsing involves hex conversion
- 16 bytes storage (compact)
- String representation is 36 characters (with hyphens)
- Hash code computation is efficient
- Byte comparison is fast

## Thread Safety

- UUID instances are immutable (bytes are read-only)
- Safe to share across threads
- Each thread can generate its own UUIDs
- No synchronization needed

## Collision Probability

UUIDs are 128-bit values:
- Total possible UUIDs: 2^128 ≈ 3.4 × 10^38
- Probability of collision is astronomically low
- Safe to assume uniqueness in practice

## Notes

- Implements Hashable, Comparable, and ToString
- Uses 16 bytes (128 bits) for storage
- Standard format with hyphens: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
- Random UUIDs use system randomness
- Invalid UUIDs (wrong byte size) result in empty string
- Byte order is preserved during parsing
- Case-insensitive parsing (normalized to lowercase)
- Hyphens are optional in input string
- Output always includes hyphens
- Implements lexicographic byte comparison
- Used with Thrift via TSerializable extension
- Immutable after creation
- Thread-safe for reading
- No UUID version field explicitly set (random bytes)

