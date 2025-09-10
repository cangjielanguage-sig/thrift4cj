package gen_test

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import thrift4cj.Data
import thrift4cj.TByteArrayTransport
import thrift4cj.TJSONProtocol
import thrift4cj.TList
import thrift4cj.TSet
import thrift4cj.TMap
import thrift4cj.UUID
import gen_test.structs.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration 'gen_test.consts'.

// cjlint-ignore -start !G.FUN.01 // The function is recommended to have no more than 50 lines of code.
@Test
class ExampleStructsTest {
    private var byteArrayTransport: TByteArrayTransport
    private var jsonProtocol: TJSONProtocol

    init() {
        byteArrayTransport = TByteArrayTransport()
        jsonProtocol = TJSONProtocol(byteArrayTransport)
    }

    @TestCase
    func testGeoLocationRoundtrip(): Unit {
        // Given
        let locationBJ = GeoLocation(39.9042, 116.4074, Some("Beijing"), Some(CountryCode.CN))
        let locationNY = GeoLocation(40.7128, 74.0060, Some("NY"), Some(CountryCode.US))
        let locationVN = GeoLocation(49.2827, 123.1207, Some("Vancouver"), Some(CountryCode.CA))

        // When: write three records
        locationBJ.write(jsonProtocol)
        locationNY.write(jsonProtocol)
        locationVN.write(jsonProtocol)

        // Then: renewLocationNYad back and assert equality
        let newLocationBJ = GeoLocation.read(jsonProtocol)
        let newLocationNY = GeoLocation.read(jsonProtocol)
        let newLocationVN = GeoLocation.read(jsonProtocol)

        @Assert(locationBJ, newLocationBJ)
        @Assert(locationNY, newLocationNY)
        @Assert(locationVN, newLocationVN)
    }

    @TestCase
    func testGeoLocationMetadataRoundtripAllFields(): Unit {
        // Fresh buffer for this test
        byteArrayTransport.clear()

        // Given: build nested values
        let home = GeoLocation(37.7749, -122.4194, Some("San Francisco"), Some(CountryCode.US))
        let la = GeoLocation(34.0522, -118.2437, Some("Los Angeles"), Some(CountryCode.US))
        let ny = GeoLocation(40.7128, -74.0060, Some("New York"), Some(CountryCode.US))

        let scores = TList<Int32>([1, 5, 9])
        let bonusScores = TList<Int32>([3, 3])
        let tags = TSet<String>(["travel", "food", "photography"])
        let labels = TSet<String>(["urgent", "personal"])
        let nameToScore = TMap<String, Int32>([("Alice", 100), ("Bob", 90)])
        let altNameToScore = TMap<String, Int32>([("Charlie", 80)])
        let journeys = TList<GeoLocation>([la, ny])
        let plannedJourneys = TList<GeoLocation>([home])
        let visitedCountries = TSet<CountryCode>([CountryCode.US, CountryCode.CA])
        let wishlistCountries = TSet<CountryCode>([CountryCode.CN, CountryCode.FR])
        let cityToLocation = TMap<String, GeoLocation>([("SF", home), ("LA", la)])
        let altCityToLocation = TMap<String, GeoLocation>([("NY", ny)])
        let countryToRank = TMap<CountryCode, Int32>([(CountryCode.US, 1), (CountryCode.CA, 2)])
        let historicalCountryRank = TMap<CountryCode, Int32>([(CountryCode.US, 3)])

        let corrId = UUID("123e4567-e89b-12d3-a456-426614174000")
        let reqId = UUID("123e4567-e89b-12d3-a456-426614174111")

        let meta = GeoLocationMetadata(
            true,
            Some(true),
            Int8(5),
            Some(Int8(7)),
            Int16(123),
            Some(Int16(200)),
            Int32(1000),
            Some(Int32(1200)),
            Int64(123456789),
            Some(Int64(888888888)),
            0.75,
            Some(0.80),
            "Trip Report",
            Some("Summer 2024"),
            Data("payload-bytes"),
            Some(Data("meta-bytes")),
            corrId,
            Some(reqId),
            CountryCode.US,
            Some(CountryCode.CA),
            home,
            Some(ny),
            scores,
            Some(bonusScores),
            tags,
            Some(labels),
            nameToScore,
            Some(altNameToScore),
            journeys,
            Some(plannedJourneys),
            visitedCountries,
            Some(wishlistCountries),
            cityToLocation,
            Some(altCityToLocation),
            countryToRank,
            Some(historicalCountryRank)
        )

        // When
        meta.write(jsonProtocol)
        let roundtripped = GeoLocationMetadata.read(jsonProtocol)

        // Then
        @Assert(meta, roundtripped)
    }

    @TestCase
    func testGeoLocationMetadataRoundtripRequiredOnly(): Unit {
        // Fresh buffer for this test
        byteArrayTransport.clear()

        // Given: all optional fields are None, required are set
        let home = GeoLocation(52.5200, 13.4050, None, Some(CountryCode.DE))
        let journeys = TList<GeoLocation>([home])
        let scores = TList<Int32>([1])
        let tags = TSet<String>(["tag"])
        let nameToScore = TMap<String, Int32>([("a", 1)])
        let visited = TSet<CountryCode>([CountryCode.DE])
        let city2loc = TMap<String, GeoLocation>([("Berlin", home)])
        let country2rank = TMap<CountryCode, Int32>([(CountryCode.DE, 1)])
        let corrId = UUID("00000000-0000-0000-0000-000000000001")

        let meta = GeoLocationMetadata(
            true,
            None,
            Int8(1),
            None,
            Int16(2),
            None,
            Int32(3),
            None,
            Int64(4),
            None,
            1.5,
            None,
            "Only Required",
            None,
            Data("p"),
            None,
            corrId,
            None,
            CountryCode.DE,
            None,
            home,
            None,
            scores,
            None,
            tags,
            None,
            nameToScore,
            None,
            journeys,
            None,
            visited,
            None,
            city2loc,
            None,
            country2rank,
            None
        )

        // When
        meta.write(jsonProtocol)
        let roundtripped = GeoLocationMetadata.read(jsonProtocol)

        // Then
        @Assert(meta, roundtripped)
    }

    @TestCase
    func testGeoLocationMetadataInequalityOnFieldChange(): Unit {
        // Fresh buffer for this test
        byteArrayTransport.clear()

        // Given
        let home = GeoLocation(0.0, 0.0, None, None)
        let metaA = GeoLocationMetadata(
            false,
            None,
            Int8(0),
            None,
            Int16(0),
            None,
            Int32(0),
            None,
            Int64(0),
            None,
            0.0,
            None,
            "",
            None,
            Data(""),
            None,
            UUID("00000000-0000-0000-0000-000000000000"),
            None,
            CountryCode.CA,
            None,
            home,
            None,
            TList<Int32>(),
            None,
            TSet<String>(),
            None,
            TMap<String, Int32>(),
            None,
            TList<GeoLocation>(),
            None,
            TSet<CountryCode>(),
            None,
            TMap<String, GeoLocation>(),
            None,
            TMap<CountryCode, Int32>(),
            None
        )

        // Make a copy and tweak one required field
        var metaB = GeoLocationMetadata(metaA)
        metaB.setPriority(Int8(1))

        // When/Then: metaA != metaB
        @Expect(false, metaA == metaB)
    }
}
// cjlint-ignore -end !G.FUN.01
