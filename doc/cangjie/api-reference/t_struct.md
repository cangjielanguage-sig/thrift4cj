# TStruct

Base interface for Thrift struct types. Defines the common contract for all Thrift struct implementations. Provides serialization, comparison, and hashing capabilities along with validation requirements for struct data integrity.

## Interface Declaration

```cangjie
public interface TStruct<T> <: TSerializable<T> & Comparable<T> & Hashable 
    where T <: TStruct<T>
```

## Type Parameters

- `T` - the concrete struct type that implements this interface

## Static Methods

### `thriftType(): TType`

Get the Thrift type for struct instances.

**Returns:**
- `TType` - TType.STRUCT

## Operators

### `operator func !=(other: T): Bool`

Compares this instance with another for inequality.

**Parameters:**
- `other: T` - the instance to compare with

**Returns:**
- `Bool` - true if instances are not equal, false if they are equal

## Instance Methods

### `validate(): Unit`

Validate the struct instance. Performs validation checks on the struct instance to ensure data integrity and correctness according to the struct's schema. Should throw an exception if validation fails.

## Inherited Capabilities

From `TSerializable<T>`:
- `static func read(proto: TProtocol): T` - deserialize from protocol
- `func write(proto: TProtocol): Unit` - serialize to protocol

From `Comparable<T>`:
- `func compare(that: T): Ordering` - compare with another instance
- `operator func ==(other: T): Bool` - equality comparison
- `operator func <(other: T): Bool` - less than comparison
- `operator func >(other: T): Bool` - greater than comparison
- `operator func <=(other: T): Bool` - less than or equal comparison
- `operator func >=(other: T): Bool` - greater than or equal comparison

From `Hashable`:
- `func hashCode(): Int64` - compute hash code

## Purpose

TStruct provides:
- Common interface for all Thrift structs
- Type-safe serialization and deserialization
- Comparison and ordering capabilities
- Hash code computation for collections
- Validation framework for data integrity
- Foundation for generated struct code

## Usage Examples

### Implementing TStruct

```cangjie
public class User <: TStruct<User> {
    public let id: Int32
    public let name: String
    public let email: ?String
    public let age: Int16
    
    public init(id: Int32, name: String, email: ?String = None, age: Int16 = 0) {
        this.id = id
        this.name = name
        this.email = email
        this.age = age
    }
    
    // TSerializable implementation
    public static func read(proto: TProtocol): User {
        proto.readStructBegin()
        
        var id: ?Int32 = None
        var name: ?String = None
        var email: ?String = None
        var age: ?Int16 = None
        
        while (true) {
            let field = proto.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            
            match (field.fieldId) {
                case 1 => id = proto.readInt32()
                case 2 => name = proto.readString()
                case 3 => email = proto.readString()
                case 4 => age = proto.readInt16()
                case _ => TProtocolUtil.skip(proto, field.fieldType)
            }
            proto.readFieldEnd()
        }
        
        proto.readStructEnd()
        
        let user = User(
            id.getOrThrow(),
            name.getOrThrow(),
            email,
            age ?? 0
        )
        user.validate()
        return user
    }
    
    public func write(proto: TProtocol): Unit {
        validate()
        
        proto.writeStructBegin("User")
        proto.writeFieldInt32(1, "id", this.id)
        proto.writeFieldString(2, "name", this.name)
        proto.writeFieldString(3, "email", this.email)
        proto.writeFieldInt16(4, "age", this.age)
        proto.writeFieldStop()
        proto.writeStructEnd()
    }
    
    // Comparable implementation
    public func compare(that: User): Ordering {
        // Compare by id
        let idCmp = this.id.compare(that.id)
        if (idCmp != Ordering.EQ) {
            return idCmp
        }
        // Then by name
        return this.name.compare(that.name)
    }
    
    // Equatable implementation
    public operator func ==(other: User): Bool {
        this.id == other.id &&
        this.name == other.name &&
        this.email == other.email &&
        this.age == other.age
    }
    
    // Hashable implementation
    public func hashCode(): Int64 {
        var hash: Int64 = 17
        hash = 31 * hash + Int64(this.id)
        hash = 31 * hash + this.name.hashCode()
        hash = 31 * hash + (this.email?.hashCode() ?? 0)
        hash = 31 * hash + Int64(this.age)
        return hash
    }
    
    // Validation implementation
    public func validate(): Unit {
        if (this.id <= 0) {
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "User ID must be positive"
            )
        }
        if (this.name.isEmpty()) {
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "User name cannot be empty"
            )
        }
        if (this.age < 0 || this.age > 150) {
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "User age must be between 0 and 150"
            )
        }
    }
}
```

### Using TStruct

```cangjie
// Create instance
let user = User(
    id: 1,
    name: "Alice",
    email: Some("alice@example.com"),
    age: 25
)

// Validate
try {
    user.validate()
    println("User is valid")
} catch (e: TProtocolException) {
    println("Validation failed: ${e.message}")
}

// Serialize
let transport = TMemoryBufferTransport()
let protocol = TBinaryProtocol(transport)
user.write(protocol)

// Deserialize
let readUser = User.read(protocol)

// Compare
if (user == readUser) {
    println("Users are equal")
}

// Use in collections
let users = HashSet<User>()
users.add(user)

// Sort
let userList = ArrayList<User>([user1, user2, user3])
userList.sort()
```

### Validation Examples

```cangjie
// Required field validation
public func validate(): Unit {
    if (this.requiredField.isNone()) {
        throw TProtocolException(
            TProtocolException.INVALID_DATA,
            "Required field 'requiredField' is missing"
        )
    }
}

// Range validation
public func validate(): Unit {
    if (this.count < 0 || this.count > 1000) {
        throw TProtocolException(
            TProtocolException.INVALID_DATA,
            "Count must be between 0 and 1000"
        )
    }
}

// Format validation
public func validate(): Unit {
    if (!this.email.matches(emailRegex)) {
        throw TProtocolException(
            TProtocolException.INVALID_DATA,
            "Invalid email format"
        )
    }
}

// Cross-field validation
public func validate(): Unit {
    if (this.startDate > this.endDate) {
        throw TProtocolException(
            TProtocolException.INVALID_DATA,
            "Start date must be before end date"
        )
    }
}

// Nested validation
public func validate(): Unit {
    this.address.validate()
    for (item in this.items) {
        item.validate()
    }
}
```

## Comparison Implementation

```cangjie
// Single field comparison
public func compare(that: User): Ordering {
    this.id.compare(that.id)
}

// Multi-field comparison
public func compare(that: User): Ordering {
    // Compare by priority field first
    let priorityCmp = this.priority.compare(that.priority)
    if (priorityCmp != Ordering.EQ) {
        return priorityCmp
    }
    
    // Then by name
    let nameCmp = this.name.compare(that.name)
    if (nameCmp != Ordering.EQ) {
        return nameCmp
    }
    
    // Finally by ID
    return this.id.compare(that.id)
}

// With optional fields
public func compare(that: User): Ordering {
    // Use helper from TSerializable
    let emailCmp = this.compare(this.email, that.email)
    if (emailCmp != Ordering.EQ) {
        return emailCmp
    }
    
    return this.id.compare(that.id)
}
```

## Hash Code Implementation

```cangjie
// Simple hash
public func hashCode(): Int64 {
    this.id.hashCode()
}

// Multi-field hash
public func hashCode(): Int64 {
    var hash: Int64 = 17
    hash = 31 * hash + Int64(this.id)
    hash = 31 * hash + this.name.hashCode()
    hash = 31 * hash + Int64(this.status.rawValue)
    return hash
}

// With optional fields
public func hashCode(): Int64 {
    var hash: Int64 = 17
    hash = 31 * hash + Int64(this.id)
    hash = 31 * hash + (this.email?.hashCode() ?? 0)
    return hash
}

// With collections
public func hashCode(): Int64 {
    var hash: Int64 = 17
    hash = 31 * hash + Int64(this.id)
    for (item in this.items) {
        hash = 31 * hash + item.hashCode()
    }
    return hash
}
```

## Using in Collections

```cangjie
// HashSet (requires Hashable)
let users = HashSet<User>()
users.add(user1)
users.add(user2)

if (users.contains(user1)) {
    println("User found")
}

// HashMap (requires Hashable)
let userMap = HashMap<User, String>()
userMap[user1] = "active"
userMap[user2] = "inactive"

// ArrayList with sorting (requires Comparable)
let userList = ArrayList<User>([user3, user1, user2])
userList.sort()  // Uses compare() method

// TreeSet (requires Comparable)
let sortedUsers = TreeSet<User>()
sortedUsers.add(user1)
sortedUsers.add(user2)
```

## Nested Structs

```cangjie
public class Address <: TStruct<Address> {
    public let street: String
    public let city: String
    
    // Implementation...
    
    public func validate(): Unit {
        if (street.isEmpty()) {
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "Street cannot be empty"
            )
        }
    }
}

public class Person <: TStruct<Person> {
    public let name: String
    public let address: Address
    
    // Implementation...
    
    public func validate(): Unit {
        if (name.isEmpty()) {
            throw TProtocolException(
                TProtocolException.INVALID_DATA,
                "Name cannot be empty"
            )
        }
        // Validate nested struct
        address.validate()
    }
}
```

## Best Practices

1. **Always implement validate()**: Ensure data integrity
2. **Call validate() after reading**: Catch invalid data early
3. **Call validate() before writing**: Prevent sending invalid data
4. **Implement proper equality**: Include all fields
5. **Implement consistent hashCode()**: Must match equality
6. **Implement meaningful compare()**: Define natural ordering
7. **Handle optional fields**: Check for None in all methods
8. **Validate nested structs**: Call validate() recursively
9. **Throw descriptive exceptions**: Help debugging
10. **Test all edge cases**: Empty strings, null values, ranges

## Common Patterns

### Builder Pattern

```cangjie
public class UserBuilder {
    private var id: ?Int32 = None
    private var name: ?String = None
    private var email: ?String = None
    
    public func setId(id: Int32): UserBuilder {
        this.id = Some(id)
        return this
    }
    
    public func setName(name: String): UserBuilder {
        this.name = Some(name)
        return this
    }
    
    public func setEmail(email: String): UserBuilder {
        this.email = Some(email)
        return this
    }
    
    public func build(): User {
        let user = User(
            id.getOrThrow(),
            name.getOrThrow(),
            email
        )
        user.validate()
        return user
    }
}

// Usage
let user = UserBuilder()
    .setId(1)
    .setName("Alice")
    .setEmail("alice@example.com")
    .build()
```

### Copy with Modifications

```cangjie
public func withName(newName: String): User {
    let copy = User(
        this.id,
        newName,
        this.email,
        this.age
    )
    copy.validate()
    return copy
}

// Usage
let updatedUser = user.withName("Bob")
```

## Testing

```cangjie
@Test
func testUserValidation() {
    // Valid user
    let validUser = User(1, "Alice", None, 25)
    validUser.validate()  // Should not throw
    
    // Invalid ID
    let invalidIdUser = User(-1, "Alice", None, 25)
    try {
        invalidIdUser.validate()
        assert(false, "Should have thrown")
    } catch (e: TProtocolException) {
        assert(e.message.contains("positive"))
    }
    
    // Empty name
    let emptyNameUser = User(1, "", None, 25)
    try {
        emptyNameUser.validate()
        assert(false, "Should have thrown")
    } catch (e: TProtocolException) {
        assert(e.message.contains("empty"))
    }
}

@Test
func testUserSerialization() {
    let user = User(1, "Alice", Some("alice@example.com"), 25)
    
    // Serialize
    let transport = TMemoryBufferTransport()
    let protocol = TBinaryProtocol(transport)
    user.write(protocol)
    
    // Deserialize
    let readUser = User.read(protocol)
    
    // Verify
    assert(user == readUser)
    assert(user.hashCode() == readUser.hashCode())
}
```

## Notes

- Interface for all Thrift struct types
- Combines TSerializable, Comparable, and Hashable
- thriftType() always returns TType.STRUCT
- validate() should be called after reading and before writing
- Inequality operator (!= ) provided with default implementation
- Typically implemented by generated code
- Can be implemented manually for custom structs
- Equality must be consistent with hashCode()
- Comparison defines natural ordering
- Validation failures should throw TProtocolException
- Used extensively in Thrift services
- Foundation for type-safe RPC
- Enables use in standard collections
- Supports nested struct composition

