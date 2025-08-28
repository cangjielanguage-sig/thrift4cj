namespace cangjie thrift4cj_cangjie_benchmarks.jobs
namespace java thrift4cj_cangjie_benchmarks.jobs

/**
 * Country code in ISO 3166-1 alpha-2 format
 */
enum CountryCode {
    CA = 1
    CN = 2
    DE = 3
    ES = 4
    FR = 5
    RU = 6
    US = 7
}

/**
 * User location information
 */
struct GeoLocation {
    /**
     * Latitude in degrees
     */
    1: required double latitude,
    
    /**
     * Longitude in degrees
     */
    2: required double longitude,
    
    /**
     * City (optional)
     */
    3: optional string city,
    
    /**
     * Country code in ISO 3166-1 alpha-2 format
     */
    4: optional CountryCode countryCode
}
