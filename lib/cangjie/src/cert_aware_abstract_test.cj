package thrift4cj

import stdx.crypto.x509.X509Certificate
import stdx.crypto.x509.PrivateKey
import stdx.log.Logger
import stdx.log.getGlobalLogger
import std.fs.Path
import std.fs.File
import std.fs.exists
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.TestSuiteBuilder
import std.unittest.UnitTestCase
import std.unittest.testmacro.TestTemplate

@TestTemplate
public abstract class CertAwareAbstractTest {
    static let LOGGER: Logger = getGlobalLogger()

    public var certs: Array<X509Certificate>

    public var key: PrivateKey

    /**
     * Load test credentials from files.
     * @return Tuple containing an array of X509 certificates and a PrivateKey.
     * @throws IllegalArgumentException if the cert/key files are not found.
     */
    public init() {
        let certPath = Path("../../test/keys/server.crt")
        let keyPath = Path("../../test/keys/server.key")
        if (!exists(certPath) || !exists(keyPath)) {
            throw IllegalArgumentException("Test cert/key files not found")
        }
        let certPem = String.fromUtf8(File.readFrom(certPath))
        let keyPem = String.fromUtf8(File.readFrom(keyPath))
        certs = X509Certificate.decodeFromPem(certPem)
        key = PrivateKey.decodeFromPem(keyPem)
    }
}
