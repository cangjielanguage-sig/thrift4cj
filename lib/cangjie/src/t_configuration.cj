package thrift4cj

public class TConfiguration {
    public static let DEFAULT_MAX_MESSAGE_SIZE: Int = 100 * 1024 * 1024
    public static let DEFAULT_MAX_FRAME_SIZE: Int = 16384000
    public static let DEFAULT_RECURSION_DEPTH: Int = 64

    public static let DEFAULT: TConfiguration = TConfigurationBuilder().build()

    private var maxMessageSize: Int
    private var maxFrameSize: Int
    private var recursionLimit: Int

    init() {
        this(DEFAULT_MAX_MESSAGE_SIZE, DEFAULT_MAX_FRAME_SIZE, DEFAULT_RECURSION_DEPTH)
    }

    init(maxMessageSize: Int, maxFrameSize: Int) {
        this(maxMessageSize, maxFrameSize, DEFAULT_RECURSION_DEPTH)
    }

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

    public static func custom(): TConfigurationBuilder {
        TConfigurationBuilder()
    }
}

public class TConfigurationBuilder {
    private var maxMessageSize: Int
    private var maxFrameSize: Int
    private var recursionLimit: Int

    public init() {
        this.maxFrameSize = TConfiguration.DEFAULT_MAX_FRAME_SIZE
        this.maxMessageSize = TConfiguration.DEFAULT_MAX_MESSAGE_SIZE
        this.recursionLimit = TConfiguration.DEFAULT_RECURSION_DEPTH
    }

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

    public func build(): TConfiguration {
        TConfiguration(maxMessageSize, maxFrameSize, recursionLimit)
    }
}
