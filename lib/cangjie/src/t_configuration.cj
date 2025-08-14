package thrift4cj

class TConfiguration {
    public static let DEFAULT_MAX_MESSAGE_SIZE: Int = 100 * 1024 * 1024
    public static let DEFAULT_MAX_FRAME_SIZE: Int = 16384000
    
    private var maxMessageSize: Int
    private var maxFrameSize: Int
    
    init() {
        this(DEFAULT_MAX_MESSAGE_SIZE, DEFAULT_MAX_FRAME_SIZE)
    }
    
    init(maxMessageSize: Int, maxFrameSize: Int) {
        this.maxFrameSize = maxFrameSize
        this.maxMessageSize = maxMessageSize
    }
    
    public func getMaxMessageSize(): Int {
        return maxMessageSize
    }
    
    public func getMaxFrameSize(): Int {
        return maxFrameSize
    }
    
    public func setMaxMessageSize(maxMessageSize: Int) {
        this.maxMessageSize = maxMessageSize
    }
    
    public func setMaxFrameSize(maxFrameSize: Int) {
        this.maxFrameSize = maxFrameSize
    }
    

}
