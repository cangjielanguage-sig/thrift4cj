package thrift_benchmark_cangjie

import std.argopt.parseArguments
import std.argopt.ArgumentSpec
import std.argopt.ArgumentMode

public class Config {
    private static var singletonOpt: ?Config = Option<Config>.None
    public static let UNKNOWN_PLATFORM: String = "unknown_platform"

    private let plaftform: String

    private init(args: Array<String>) {
        var cmdArgs = parseArguments(args, [Long("platform", RequiredValue)])
        if (let Some(p) <- cmdArgs.options.get("platform")) {
            plaftform = p
        } else {
            plaftform = UNKNOWN_PLATFORM
        }
    }

    public static func createInstance(args: Array<String>): Config {
        let config = Config(args)
        singletonOpt = Option.Some(config)
        config
    }

    public static func getInstance(): Config {
        return match (singletonOpt) {
            case Option<Config>.Some(singleton) => singleton
            case Option<Config>.None => throw IllegalStateException( // cjlint-ignore !G.ERR.01 - The exception types that may be thrown should be described in the API comments
                "createInstance must be called once prior calling getInstance()")
        }
    }

    public prop protocolTypes: Array<ProtocolType> {
        get() {
            [ProtocolType.Binary, ProtocolType.Compact, ProtocolType.Json]
        }
    }

    public prop transportTypes: Array<TransportType> {
        get() {
            [TransportType.PagedByteArray, TransportType.ByteArray, TransportType.Nullable]
        }
    }

    public prop printDetails: Bool {
        get() {
            false
        }
    }

    public prop numberOfWarmupIterations: Int64 {
        get() {
            5000
        }
    }

    public prop numberOfIterations: Int64 {
        get() {
            15000
        }
    }

    public prop pageSize: Int64 {
        get() {
            2 * 1024 * 1024
        }
    }

    public prop numberOfPagesToPreAllocate: Int64 {
        get() {
            20
        }
    }

    public prop numberOfBatches: Int64 {
        get() {
            10
        }
    }

    public prop numberOfRecordsToWrite: Int64 {
        get() {
            3
        }
    }

    public prop numberOfRecordsToRead: Int64 {
        get() {
            3
        }
    }

    public prop plaftformName: String {
        get() {
            plaftform
        }
    }

    public prop isPlaftformUnknown: Bool {
        get() {
            plaftform == UNKNOWN_PLATFORM
        }
    }
}
