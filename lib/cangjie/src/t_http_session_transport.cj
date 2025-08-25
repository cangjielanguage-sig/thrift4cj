package thrift4cj

import std.sync.Condition
import std.sync.Mutex
import std.collection.HashMap
import stdx.net.http.Client
import stdx.net.http.HttpHeaders
import stdx.net.http.HttpRequestBuilder

/**
 * HTTP Session transport.
 */
public class THTTPSessionTransport <: TEndpointTransport & TAsyncTransport {
    private let factory: THTTPSessionFactory
    private var requestData: Data = Data()
    private var responseData: Data = Data()
    private var responseDataOffset: Int32 = 0

    public init(factory: THTTPSessionFactory) {
        this.factory = factory
    }

    /**
     * Constructor with factory and configuration
     */
    public init(config: TConfiguration, factory: THTTPSessionFactory) {
        super(config: config)
        this.factory = factory
    }

    /**
     * Reads exactly size bytes or throws EndOfFile if not enough data available.
     * @throws TTransportError when not enough bytes are available
     */
    public func readAll(size: Int32): Data {
        let d = read(size)
        if (Int32(d.size) != size) {
            throw TTransportException(TTransportException.END_OF_FILE, "Not enough bytes available")
        }
        d
    }

    /**
     * Reads up to size bytes from the last HTTP response body.
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))

        let avail = Int32(responseData.size) - responseDataOffset
        if (size <= 0 || avail <= 0) {
            return Data()
        }
        let take = if (avail < size) {
            avail
        } else {
            size
        }
        let start = Int64(responseDataOffset)
        let stop = Int64(responseDataOffset + take)
        let slice = responseData[start..stop]
        responseDataOffset += Int32(slice.size)
        slice
    }

    /**
     * Buffers request data to be sent on the next flush.
     */
    public func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        requestData = requestData.concat(data)
    }

    /**
     * Sends buffered request via the factory client and stages the response for reads.
     * Calls completion with optional transport error when status != 200.
     */
    public override func flush(completion: (TAsyncTransport, ?TTransportException) -> Unit): Unit {
        let payload = requestData
        requestData = Data()
        let selfRef = this
        spawn {
            var error: ?TTransportException = None
            let (status, body) = selfRef.factory.post(payload)

            if (status != 200_i32) {
                error = if (status == 401_i32) {
                    THTTPTransportException("Authentication Error")
                } else {
                    THTTPTransportException("Invalid HTTP Status Code ${status}")
                }
            }

            selfRef.factory.validateResponse?(status, body)

            selfRef.responseDataOffset = 0
            if (error.isSome()) {
                selfRef.responseData = Data()
            } else {
                selfRef.responseData = body
            }
            selfRef.resetConsumedMessageSize(-1)
            completion(selfRef, error)
        }
    }

    /**
     * Synchronous convenience wrapper that blocks until completion is invoked.
     * @throws TError when the asynchronous flush completes with an error
     */
    public func flush(): Unit {
        let lock = Mutex()
        let cond = synchronized(lock) {
            lock.condition()
        }
        let done = Box<Bool>(false)
        let errOpt: Box<?TTransportException> = Box(None)
        flush({
            _, e => synchronized(lock) {
                errOpt.value = e
                done.value = true
                cond.notify()
            }
        })
        synchronized(lock) {
            while (!done.value) {
                cond.wait()
            }
        }
        if (let Some(e) <- errOpt.value) {
            throw e
        }
        super.flush()
    }
}

/**
 * Factory holding shared config and constructing THTTPSessionTransport.
 */
public class THTTPSessionFactory <: TAsyncTransportFactory {
    public var validateResponse: ?(Int32, Data) -> Unit = None
    public var client: Client
    public var url: String
    public var headers: HashMap<String, String>

    /**
     * Configure default headers similar to Swift implementation.
     */
    public static func defaultHeaders(protocolName: ?String): HashMap<String, String> {
        var h = HashMap<String, String>()
        var thriftContentType = "application/x-thrift"
        if (let Some(p) <- protocolName) {
            thriftContentType = thriftContentType + "; p=" + p
        }
        h.add("Content-Type", thriftContentType)
        h.add("Accept", thriftContentType)
        h.add("User-Agent", "Thrift/Cangjie (Session)")
        h
    }

    public init(client!: Client, url!: String, protocolName!: ?String = None) {
        this.client = client
        this.url = url
        this.headers = THTTPSessionFactory.defaultHeaders(protocolName)
    }

    public func setupDefaultsForHeaders(protocolName: ?String): Unit {
        this.headers = THTTPSessionFactory.defaultHeaders(protocolName)
    }

    public func newTransport(): TTransport {
        THTTPSessionTransport(this)
    }

    /**
     * Sends a single HTTP POST request to the configured `url` using current headers.
     * The request body is provided as-is, and the full response body is read into memory.
     *
     * - Returns: tuple of (statusCode, responseBody)
     * - Header source: values from `headers` at the time of invocation
     * - Blocking: this method performs a synchronous request/response roundtrip
     *
     * @param body request payload to send
     * @return (Int32 HTTP status code, Data response body bytes)
     */
    public func post(body: Data): (Int32, Data) {
        // Build HttpHeaders from HashMap
        let httpHeaders = HttpHeaders()
        for ((k, v) in headers) {
            httpHeaders.set(k, v)
        }
        // Build request
        let request = HttpRequestBuilder().post().url(url).body(body).setHeaders(httpHeaders).build()
        // Send synchronously
        let response = client.send(request)
        // Drain response body to Data
        let buf = Data(4096, repeat: 0)
        var out = Data()
        while (true) {
            let n = response.body.read(buf)
            if (n <= 0) {
                break
            }
            out = out.concat(buf.slice(0, n))
        }
        (Int32(response.status), out)
    }
}
