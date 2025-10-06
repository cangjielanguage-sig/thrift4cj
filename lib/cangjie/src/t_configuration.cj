package thrift4cj

/**
 * @brief Configuration class for Thrift operations.
 * Provides settings for message size limits, frame size limits,
 * and recursion depth to prevent resource exhaustion attacks.
 */
public class TConfiguration {
    public static let DEFAULT_MAX_MESSAGE_SIZE: Int = 100 * 1024 * 1024
    public static let DEFAULT_MAX_FRAME_SIZE: Int = 16384000
    public static let DEFAULT_RECURSION_DEPTH: Int = 64

    public static let DEFAULT: TConfiguration = TConfigurationBuilder().build()

    private var maxMessageSize: Int
    private var maxFrameSize: Int
    private var recursionLimit: Int

    /**
     * @brief Creates a TConfiguration with default settings.
     */
    init() {
        this(DEFAULT_MAX_MESSAGE_SIZE, DEFAULT_MAX_FRAME_SIZE, DEFAULT_RECURSION_DEPTH)
    }

    /**
     * @brief Creates a TConfiguration with custom message and frame size limits.
     * @param maxMessageSize Maximum allowed message size in bytes
     * @param maxFrameSize Maximum allowed frame size in bytes
     */
    init(maxMessageSize: Int, maxFrameSize: Int) {
        this(maxMessageSize, maxFrameSize, DEFAULT_RECURSION_DEPTH)
    }

    /**
     * @brief Creates a TConfiguration with all custom settings.
     * @param maxMessageSize Maximum allowed message size in bytes
     * @param maxFrameSize Maximum allowed frame size in bytes
     * @param recursionLimit Maximum allowed recursion depth
     */
    init(maxMessageSize: Int, maxFrameSize: Int, recursionLimit: Int) {
        this.maxFrameSize = maxFrameSize
        this.maxMessageSize = maxMessageSize
        this.recursionLimit = recursionLimit
    }

    public func getMaxMessageSize(): Int {
        return maxMessageSize
    }

    public func getMaxFrameSize(): Int {
        return maxFrameSize
    }

    public func getRecursionLimit(): Int {
        return recursionLimit
    }

    public func setMaxMessageSize(maxMessageSize: Int): Unit {
        this.maxMessageSize = maxMessageSize
    }

    public func setMaxFrameSize(maxFrameSize: Int): Unit {
        this.maxFrameSize = maxFrameSize
    }

    public func setRecursionLimit(recursionLimit: Int): Unit {
        this.recursionLimit = recursionLimit
    }

    /**
     * @brief Creates a custom configuration builder.
     * @return A new TConfigurationBuilder for fluent configuration
     */
    public static func custom(): TConfigurationBuilder {
        TConfigurationBuilder()
    }
}

/**
 * @brief Builder class for creating TConfiguration instances.
 * Provides a fluent API for configuring Thrift settings.
 */
public class TConfigurationBuilder {
    private var maxMessageSize: Int
    private var maxFrameSize: Int
    private var recursionLimit: Int

    /**
     * @brief Creates a new configuration builder with default values.
     */
    public init() {
        this.maxFrameSize = TConfiguration.DEFAULT_MAX_FRAME_SIZE
        this.maxMessageSize = TConfiguration.DEFAULT_MAX_MESSAGE_SIZE
        this.recursionLimit = TConfiguration.DEFAULT_RECURSION_DEPTH
    }

    /**
     * @brief Set the maximum message size.
     * @param maxMessageSize Maximum allowed message size in bytes
     * @return This builder for method chaining
     */
    public func setMaxMessageSize(maxMessageSize: Int): TConfigurationBuilder {
        this.maxMessageSize = maxMessageSize
        this
    }

    public func setMaxFrameSize(maxFrameSize: Int): TConfigurationBuilder {
        this.maxFrameSize = maxFrameSize
        this
    }

    public func setRecursionLimit(recursionLimit: Int): TConfigurationBuilder {
        this.recursionLimit = recursionLimit
        this
    }

    /**
     * @brief Build the final TConfiguration instance.
     * @return A new TConfiguration with the specified settings
     */
    public func build(): TConfiguration {
        TConfiguration(maxMessageSize, maxFrameSize, recursionLimit)
    }
}
