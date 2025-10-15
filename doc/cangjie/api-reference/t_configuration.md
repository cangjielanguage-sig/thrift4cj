# TConfiguration

Configuration class for Thrift operations. Provides settings for message size limits, frame size limits, and recursion depth to prevent resource exhaustion attacks. This class allows fine-tuning of Thrift protocol behavior for security and performance optimization.

## Class Declaration

```cangjie
public class TConfiguration
```

## Constants

### Default Configuration Values

```cangjie
public static let DEFAULT_MAX_MESSAGE_SIZE: Int = 100 * 1024 * 1024  // 100 MB
public static let DEFAULT_MAX_FRAME_SIZE: Int = 16384000             // ~15.6 MB
public static let DEFAULT_RECURSION_DEPTH: Int = 64
```

### Default Instance

```cangjie
public static let DEFAULT: TConfiguration
```

A pre-configured TConfiguration instance with default settings.

## Constructors

### Default Constructor

```cangjie
init()
```

Creates a TConfiguration with default settings.

### Message and Frame Size Constructor

```cangjie
init(maxMessageSize: Int, maxFrameSize: Int)
```

Creates a TConfiguration with custom message and frame size limits.

**Parameters:**
- `maxMessageSize: Int` - maximum allowed message size in bytes
- `maxFrameSize: Int` - maximum allowed frame size in bytes

### Full Configuration Constructor

```cangjie
init(maxMessageSize: Int, maxFrameSize: Int, recursionLimit: Int)
```

Creates a TConfiguration with all custom settings.

**Parameters:**
- `maxMessageSize: Int` - maximum allowed message size in bytes
- `maxFrameSize: Int` - maximum allowed frame size in bytes
- `recursionLimit: Int` - maximum allowed recursion depth

## Static Methods

### `custom(): TConfigurationBuilder`

Creates a custom configuration builder.

**Returns:**
- `TConfigurationBuilder` - a new TConfigurationBuilder for fluent configuration

## Instance Methods

### Getters

#### `getMaxMessageSize(): Int`

Get the maximum message size limit.

**Returns:**
- `Int` - the maximum allowed message size in bytes

#### `getMaxFrameSize(): Int`

Get the maximum frame size limit.

**Returns:**
- `Int` - the maximum allowed frame size in bytes

#### `getRecursionLimit(): Int`

Get the maximum recursion depth limit.

**Returns:**
- `Int` - the maximum allowed recursion depth

### Setters

#### `setMaxMessageSize(maxMessageSize: Int): Unit`

Set the maximum message size limit.

**Parameters:**
- `maxMessageSize: Int` - the maximum allowed message size in bytes

#### `setMaxFrameSize(maxFrameSize: Int): Unit`

Set the maximum frame size limit.

**Parameters:**
- `maxFrameSize: Int` - the maximum allowed frame size in bytes

#### `setRecursionLimit(recursionLimit: Int): Unit`

Set the maximum recursion depth limit.

**Parameters:**
- `recursionLimit: Int` - the maximum allowed recursion depth

---

# TConfigurationBuilder

Builder class for creating TConfiguration instances. Provides a fluent API for configuring Thrift settings. This builder pattern allows for easy and readable configuration of complex TConfiguration objects with method chaining.

## Class Declaration

```cangjie
public class TConfigurationBuilder
```

## Constructor

### Default Constructor

```cangjie
public init()
```

Creates a new configuration builder with default values.

## Instance Methods

### Configuration Methods

#### `setMaxMessageSize(maxMessageSize: Int): TConfigurationBuilder`

Set the maximum message size.

**Parameters:**
- `maxMessageSize: Int` - maximum allowed message size in bytes

**Returns:**
- `TConfigurationBuilder` - this builder for method chaining

#### `setMaxFrameSize(maxFrameSize: Int): TConfigurationBuilder`

Set the maximum frame size.

**Parameters:**
- `maxFrameSize: Int` - maximum allowed frame size in bytes

**Returns:**
- `TConfigurationBuilder` - this builder for method chaining

#### `setRecursionLimit(recursionLimit: Int): TConfigurationBuilder`

Set the maximum recursion depth.

**Parameters:**
- `recursionLimit: Int` - maximum allowed recursion depth

**Returns:**
- `TConfigurationBuilder` - this builder for method chaining

#### `build(): TConfiguration`

Build the final TConfiguration instance.

**Returns:**
- `TConfiguration` - a new TConfiguration with the specified settings

## Usage Example

```cangjie
// Using the builder pattern
let config = TConfiguration.custom()
    .setMaxMessageSize(50 * 1024 * 1024)  // 50 MB
    .setMaxFrameSize(8192000)              // ~8 MB
    .setRecursionLimit(32)
    .build()

// Using the default configuration
let defaultConfig = TConfiguration.DEFAULT

// Using direct constructor
let customConfig = TConfiguration(
    maxMessageSize: 200 * 1024 * 1024,
    maxFrameSize: 32768000,
    recursionLimit: 128
)
```

## Security Notes

- **Message Size Limit**: Prevents memory exhaustion attacks by limiting maximum message size
- **Frame Size Limit**: Controls the size of individual protocol frames for efficient processing
- **Recursion Depth**: Prevents stack overflow attacks from deeply nested data structures
- Default values are designed to balance security and usability
- Adjust limits based on your application's specific requirements and security posture

