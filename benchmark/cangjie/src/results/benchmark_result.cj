package thrift_benchmark_cangjie.results

import std.sort.sort
import std.math.ceil
import std.math.sqrt
import std.math.floor
import std.math.abs
import std.collection.ArrayList

public open class BenchmarkResult {
    /**
     * @brief Number of iterations.
     */
    public let numberOfIterations: Int64

    /**
     * @brief Total duration of all iterations.
     */
    public let total: Duration

    /**
     * @brief Minimum iteration time, ns.
     */
    public let min: Float64

    /**
     * @brief Maximum iteration time, ns.
     */
    public let max: Float64

    /**
     * @brief Average (mean) iteration time, ns.
     */
    public let mean: Float64

    /**
     * @brief Median iteration time, ns.
     */
    public let median: Float64

    /**
     * @brief Standard deviation (Err), ns.
     */
    public let stdDev: Float64

    /**
     * @brief Standard deviation as percentage (Err%).
     */
    public let stdDevPercent: Float64

    /**
     * @brief 90th percentile, ns.
     */
    public let p90: Float64

    /**
     * @brief 95th percentile, ns.
     */
    public let p95: Float64

    /**
     * @brief 99th percentile, ns.
     */
    public let p99: Float64

    public init(durations: ArrayList<Duration>) {
        if (durations.size == 0) {
            throw IllegalArgumentException("Collection of durations can't be empty.") // cjlint-ignore !G.ERR.01 - The exception types that may be thrown should be described in the API comments
        }

        let n = durations.size
        this.numberOfIterations = n

        let durationsNs = ArrayList<Float64>()
        var totalDuration: Int64 = 0
        for (duration in durations) {
            durationsNs.add(Float64(duration.toNanoseconds()))
            totalDuration += duration.toNanoseconds()
        }
        this.total = Duration.nanosecond * totalDuration

        sort(durationsNs)

        this.min = durationsNs[0]
        this.max = durationsNs[n - 1]

        this.mean = calculateMean(durationsNs)
        this.median = calculateMedian(durationsNs)

        // Calculate standard deviation
        this.stdDev = calculateStandardDeviation(durationsNs, mean)
        this.stdDevPercent = if (abs(mean) > 1.0e-10) { // Proper != 0 for float numbers
            (this.stdDev / mean) * 100.0
        } else {
            0.0
        }

        // Calculate percentiles
        this.p90 = percentile(durationsNs, 0.90)
        this.p95 = percentile(durationsNs, 0.95)
        this.p99 = percentile(durationsNs, 0.99)
    }

    /**
     * @brief Calculate mean (average) from an array of values.
     * @param values Array of values
     * @return Mean value
     */
    private static func calculateMean(durations: ArrayList<Float64>): Float64 {
        var sum: Float64 = 0.0
        for (value in durations) {
            sum += value
        }
        return sum / Float64(durations.size)
    }

    /**
     * @brief Calculate median from a sorted array of values.
     * @param sortedValues Sorted array of values
     * @return Median value
     */
    private static func calculateMedian(sortedDurations: ArrayList<Float64>): Float64 {
        let n = sortedDurations.size
        if (n % 2 == 0) {
            return (sortedDurations[n / 2 - 1] + sortedDurations[n / 2]) / 2.0
        } else {
            return sortedDurations[n / 2]
        }
    }

    /**
     * @brief Calculate standard deviation from an array of values.
     * @param values Array of values
     * @param mean Mean value of the array
     * @return Standard deviation
     */
    private static func calculateStandardDeviation(durations: ArrayList<Float64>, mean: Float64): Float64 {
        var sumSquaredDiff: Float64 = 0.0
        for (value in durations) {
            let diff = value - mean
            sumSquaredDiff += diff * diff
        }
        // Use sample standard deviation (divide by n-1) for unbiased estimate
        let variance = sumSquaredDiff / Float64(durations.size - 1)
        return sqrt(variance)
    }

    /**
     * @brief Calculate percentile from sorted array.
     * @param sorted Sorted array of values
     * @param p Percentile (0.0 to 1.0)
     * @return Percentile value
     */
    private static func percentile(sortedDurations: ArrayList<Float64>, p: Float64): Float64 {
        let n = sortedDurations.size
        let index = p * Float64(n - 1)
        let lower = Int64(floor(index))
        let upper = Int64(ceil(index))

        if (lower == upper) {
            return sortedDurations[lower]
        }

        let weight = index - Float64(lower)
        return sortedDurations[lower] * (1.0 - weight) + sortedDurations[upper] * weight
    }
}
