package thrift_benchmark_cangjie.jobs

public class Config {
    public static prop printDetails: Bool {
        get() {
            false
        }
    }

    public static prop numberOfWarmupIterations: Int64 {
        get() {
            100
        }
    }

    public static prop numberOfIterations: Int64 {
        get() {
            100
        }
    }

    public static prop pageSize: Int64 {
        get() {
            1024 * 1024
        }
    }

    public static prop numberOfPagesToPreAllocate: Int64 {
        get() {
            10
        }
    }

    public static prop numberOfBatches: Int64 {
        get() {
            1000
        }
    }

    public static prop numberOfRecordsToWrite: Int64 {
        get() {
            3
        }
    }

    public static prop numberOfRecordsToRead: Int64 {
        get() {
            3
        }
    }
}
