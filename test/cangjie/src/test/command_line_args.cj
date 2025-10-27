package thrift.test

import std.argopt.parseArguments
import std.argopt.ArgumentSpec
import std.argopt.ArgumentMode
import std.collection.HashMap
import std.convert.Parsable
import std.argopt.ArgumentParseException

/*
 * Class to hold command line argument values for the thrift test application.
 * This class encapsulates all the command line arguments that can be passed
 * to the main application and provides default values for optional arguments.
 */
public class CommandLineArgs {
    // Required arguments
    public var runType: String

    // Optional arguments with defaults
    public var host: String = "127.0.0.1"
    public var port: UInt16 = 9090
    public var testLoops: Int32 = 1
    public var timeout: Int32 = 10000
    public var protocol: String = "binary"
    public var transport: String = "buffered"
    public var ssl: Bool = false
    public var zlib: Bool = false
    public var httpClient: Bool = false
    public var help: Bool = false
    public var serverType: String = "simple"
    public var multithreading: Bool = false

    /*
     * Constructor that parses command line arguments and populates the class fields.
     *
     * @param args Array of command line arguments
     * @throws ArgumentParseException if required arguments are missing or invalid
     */
    public init(args: Array<String>) {
        // Initialize uninitialized fields
        runType = ""
        const argTypeName = "type"
        const argHost = "host"
        const argPort = "port"
        const argNumTests = "testloops"
        const argTimeout = "timeout"
        const argProtocol = "protocol"
        const argTransport = "transport"
        const argSsl = "ssl"
        const argZlib = "zlib"
        const argHttpClient = "client"
        const argHelp = "help"
        const argServerType = "server-type"
        const argMultithreading = "multithreading"

        let result = parseArguments(args,
            [Long(argTypeName, RequiredValue), Long(argHost, RequiredValue), Long(argPort, RequiredValue),
                Long(argNumTests, RequiredValue), Long(argTimeout, RequiredValue), Long(argProtocol, RequiredValue),
                Long(argTransport, RequiredValue), Long(argSsl, OptionalValue), Long(argZlib, OptionalValue),
                Long(argHttpClient, OptionalValue), Long(argHelp, OptionalValue), Long(argServerType, RequiredValue),
                Long(argMultithreading, OptionalValue)])

        // Parse required argument
        if (let Some(runType) <- result.options.get(argTypeName)) {
            this.runType = runType
        } else {
            throw ArgumentParseException("--${argTypeName} is the required argument")
        }

        // Parse optional arguments
        if (let Some(hostValue) <- result.options.get(argHost)) {
            this.host = hostValue
        }

        if (let Some(portValue) <- result.options.get(argPort)) {
            this.port = UInt16.parse(portValue)
        }

        if (let Some(testLoopsValue) <- result.options.get(argNumTests)) {
            this.testLoops = Int32.parse(testLoopsValue)
        }

        if (let Some(timeoutValue) <- result.options.get(argTimeout)) {
            this.timeout = Int32.parse(timeoutValue)
        }

        if (let Some(protocolValue) <- result.options.get(argProtocol)) {
            this.protocol = protocolValue
        }

        if (let Some(transportValue) <- result.options.get(argTransport)) {
            this.transport = transportValue
        }

        if (let Some(sslValue) <- result.options.get(argSsl)) {
            this.ssl = true
        }

        if (let Some(zlibValue) <- result.options.get(argZlib)) {
            this.zlib = true
        }

        if (let Some(httpClientValue) <- result.options.get(argHttpClient)) {
            this.httpClient = httpClientValue == "true" || httpClientValue == "1"
        }

        if (let Some(helpValue) <- result.options.get(argHelp)) {
            this.help = helpValue == "true" || helpValue == "1"
        }

        if (let Some(serverTypeValue) <- result.options.get(argServerType)) {
            this.serverType = serverTypeValue
        }

        if (let Some(multithreadingValue) <- result.options.get(argMultithreading)) {
            this.multithreading = true
        }
    }

    /*
     * Check if the application should run as a server.
     *
     * @return true if runType is "server", false otherwise
     */
    public func isServer(): Bool {
        return this.runType == "server"
    }

    /*
     * Check if the application should run as a client.
     *
     * @return true if runType is "client", false otherwise
     */
    public func isClient(): Bool {
        return this.runType == "client"
    }

    /*
     * Check if the application should run as a perf client.
     *
     * @return true if runType is "perfclient", false otherwise
     */
    public func isPerfClient(): Bool {
        return this.runType == "perfclient"
    }

    /*
     * Get a string representation of the command line arguments for debugging.
     *
     * @return formatted string containing all argument values
     */
    func toString(): String {
        return "CommandLineArgs{" + "runType='${this.runType}', " + "host='${this.host}', " + "port=${this.port}, " +
            "testLoops=${this.testLoops}, " + "timeout='${this.timeout}', " + "protocol='${this.protocol}', " +
            "transport='${this.transport}', " + "ssl=${this.ssl}, " + "httpClient=${this.httpClient}, " +
            "help=${this.help}, " + "serverType=${this.serverType}, " + "multithreading=${this.multithreading}" + "}"
    }
}
