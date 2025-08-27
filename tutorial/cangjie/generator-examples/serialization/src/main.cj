package serialization_example

import thrift4cj.TJSONProtocol
import thrift4cj.TFileTransport

main(): Unit {
    let locationBJ = GeoLocation(39.9042, 116.4074, "Beijing", CountryCode.CN)
    let locationNY = GeoLocation(40.7128, 74.0060, "NY", CountryCode.US)
    let locationVn = GeoLocation(49.2827, 123.1207, "Vancouver", CountryCode.CA)

    let filename = "stream.json"
    var transport = TFileTransport(filename)
    var protocol = TJSONProtocol(transport)

    locationBJ.write(protocol)
    locationNY.write(protocol)
    locationVn.write(protocol)
    protocol.getTransport().flush()
    transport.close()

    println("[OK] - Serialization completed")

    transport = TFileTransport(filename)
    protocol = TJSONProtocol(transport)

    let newLocationBJ = GeoLocation.read(protocol)
    let newLocationNY = GeoLocation.read(protocol)
    let newLocationVan = GeoLocation.read(protocol)

    transport.close()

    compareGeoLocations(locationBJ, newLocationBJ)
    compareGeoLocations(locationNY, newLocationNY)
    compareGeoLocations(locationVn, newLocationVan)

    println("[OK] - Deserialization completed")
}

func compareGeoLocations(location: GeoLocation, newLocation: ?GeoLocation): Unit {
    if (let Some(newLocation) <- newLocation) {
        if (location == newLocation) {
            println("[OK] - Serialization and deserialization succeeded for ${location.city}")
        } else {
            println("[FAIL] - geo location objects don't match for ${location.city}")
        }
    } else {
        println("[FAIL] - Failed to load object from file for ${location.city}")
    }
}
