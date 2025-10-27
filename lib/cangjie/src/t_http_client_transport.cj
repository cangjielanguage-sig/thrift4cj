package thrift4cj

import std.sync.Condition
import std.sync.Mutex
import std.collection.HashMap
import stdx.net.http.Client
import stdx.net.http.ClientBuilder
import stdx.net.http.HttpHeaders
import stdx.net.http.HttpRequestBuilder

/**
 * @brief HTTP Client transport for Thrift operations
 * This transport provides HTTP-based communication for Thrift protocols,
 * allowing data to be sent via HTTP POST requests and responses to be
 * read from HTTP response bodies. It extends TEndpointTransport to provide
 * message size tracking and configuration support.
 */
public class THttpClientTransport <: TEndpointTransport {
    private let factory: THttpClientTransportFactory
    private var requestData: Data = Data()
    private var responseData: Data = Data()
    private var responseDataOffset: Int64 = 0

    /**
     * @brief Create HTTP client transport with factory
     * @param factory The factory used to create HTTP clients and send requests
     */
    public init(factory: THttpClientTransportFactory) {
        this.factory = factory
    }

    /**
     * @brief Create HTTP client transport with factory and configuration
     * @param config Configuration for the transport
     * @param factory The factory used to create HTTP clients and send requests
     */
    public init(config: TConfiguration, factory: THttpClientTransportFactory) {
        super(config: config)
        this.factory = factory
    }

    /**
     * @brief Read up to len bytes from the HTTP response body into the provided buffer
     * @param buffer Buffer to read data into
     * @param offset Position in the buffer to start writing
     * @param len Number of bytes to try to read
     * @return Actual number of bytes read
     */
    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }
        ensureReadBytesAvailable(len)

        let avail = responseData.size - responseDataOffset
        if (avail <= 0) {
            return 0
        }

        let take = if (avail < len) {
            avail
        } else {
            len
        }

        // Copy the slice data to the buffer
        responseData.toArray().copyTo(buffer, responseDataOffset, offset, take)
        responseDataOffset += take
        take
    }

    /**
     * @brief Buffer request data to be sent on the next flush
     * @param data The data to buffer for the next HTTP request
     */
    public override func write(data: Data): Unit {
        if (data.size == 0) {
            return
        }
        requestData = requestData.concat(data)
    }

    /**
     * @brief Send buffered request via the factory client and stage the response for reads
     * Sends the buffered request data via HTTP POST and stages the response
     * for subsequent read operations. Throws THTTPTransportException when HTTP status is not 200.
     */
    public override func flush(): Unit {
        let payload = requestData
        requestData = Data()
        var error: ?TTransportException = None
        let (status, body) = factory.post(payload)

        if (status != 200_i32) {
            error = if (status == 401_i32) {
                THTTPTransportException("Authentication Error")
            } else {
                THTTPTransportException("Invalid HTTP Status Code ${status}")
            }
        }

        factory.validateResponse?(status, body)

        responseDataOffset = 0
        if (error.isSome()) {
            responseData = Data()
        } else {
            responseData = body
        }
        resetConsumedMessageSize(-1)
        if (let Some(e) <- error) {
            throw e
        }
        super.flush()
    }
}

/**
 * @brief Factory for creating HTTP client transports
 * This factory holds shared configuration and constructs THttpClientTransport
 * instances. It manages HTTP client configuration, headers, and provides
 * methods for sending HTTP requests.
 */
public class THttpClientTransportFactory {
    public var validateResponse: ?(Int32, Data) -> Unit = None
    public var client: Client
    public var url: String
    public var headers: HashMap<String, String>

    /**
     * @brief Configure default headers for Thrift requests
     * @return HashMap containing default HTTP headers for Thrift requests
     */
    public static func defaultHeaders(): HashMap<String, String> {
        var h = HashMap<String, String>()
        var thriftContentType = "application/x-thrift"
        h.add("Content-Type", thriftContentType)
        h.add("Accept", thriftContentType)
        h.add("User-Agent", "Thrift/Cangjie (Session)")
        h
    }

    /**
     * @brief Create factory with URL
     * @param url The URL to send HTTP requests to
     */
    public init(url!: String) {
        this.client = ClientBuilder().build()
        this.url = url
        this.headers = THttpClientTransportFactory.defaultHeaders()
    }

    /**
     * @brief Set up default headers for HTTP requests
     */
    public func setupDefaultsForHeaders(): Unit {
        this.headers = THttpClientTransportFactory.defaultHeaders()
    }

    /**
     * @brief Create a new HTTP client transport instance
     * @return New THttpClientTransport instance using this factory
     */
    public func newTransport(): TTransport { //cjlint-ignore !G.ITF.04 // The return type of function is interface, please avoid directly using interface as return type, and Try to constrain the generic type by interface as return type.
        THttpClientTransport(this)
    }

    /**
     * @brief Send a single HTTP POST request to the configured URL using current headers
     * The request body is provided as-is, and the full response body is read into memory.
     * This method performs a synchronous request/response roundtrip.
     * @param body Request payload to send
     * @return Tuple of (HTTP status code, response body bytes)
     */
    public func post(body: Data): (Int32, Data) {
        // Build HttpHeaders from HashMap
        let httpHeaders = HttpHeaders() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        for ((k, v) in headers) {
            httpHeaders.set(k, v)
        }
        // Build request
        let request = HttpRequestBuilder().post().url(url).body(body.toArray()).setHeaders(httpHeaders).build()
        // Send synchronously
        let response = client.send(request)
        // Drain response body to Data
        let buf: Data = Data(4096, repeat: 0) //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        var out: Data = Data()
        while (true) {
            let n = response.body.read(buf.toArray())
            if (n <= 0) {
                break
            }
            out = out.concat(buf.slice(0, n))
        }
        (Int32(response.status), out)
    }
}
