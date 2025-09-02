namespace cangjie gen_test.structs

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

/**
 * Struct covering all base/container/enum/struct types in required/optional forms
 */
struct GeoLocationMetadata {
    1: required bool                isEnabled,
    2: optional bool                maybeEnabled,

    3: required i8                  priority,
    4: optional i8                  priorityHint,

    5: required i16                 smallCount,
    6: optional i16                 smallCountLimit,

    7: required i32                 count,
    8: optional i32                 estimatedCount,

    9: required i64                 total,
    10: optional i64                totalCap,

    11: required double             ratio,
    12: optional double             targetRatio,

    13: required string             title,
    14: optional string             subtitle,

    15: required binary             payload,
    16: optional binary             metadata,

    17: required uuid               correlationId,
    18: optional uuid               requestId,

    19: required CountryCode        country,
    20: optional CountryCode        preferredCountry,

    21: required GeoLocation        home,
    22: optional GeoLocation        lastKnownLocation,

    23: required list<i32>          scores,
    24: optional list<i32>          bonusScores,

    25: required set<string>        tags,
    26: optional set<string>        labels,

    27: required map<string, i32>   nameToScore,
    28: optional map<string, i32>   alternateNameToScore,

    29: required list<GeoLocation>  journeys,
    30: optional list<GeoLocation>  plannedJourneys,

    31: required set<CountryCode>   visitedCountries,
    32: optional set<CountryCode>   wishlistCountries,

    33: required map<string, GeoLocation> cityToLocation,
    34: optional map<string, GeoLocation> alternateCityToLocation,

    35: required map<CountryCode, i32>    countryToRank,
    36: optional map<CountryCode, i32>    historicalCountryRank
}
