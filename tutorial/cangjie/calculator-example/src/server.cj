package thrift4cj_tutorial

import std.net.TcpSocket
import std.net.TcpServerSocket
import std.net.SocketException

func runServer(host: String, port: UInt16): Unit {
    println("Run server for ${host} on port ${port}")
    try (serverSocket = TcpServerSocket(bindAt: port)) {
        serverSocket.bind()
        println("Server is listening on port ${port}")

        while (true) {
            let client = serverSocket.accept()
            println("Client connected from ${client.remoteAddress}")
            spawn {
                handleClient(client)
            }
        }
    }
}

func handleClient(client: TcpSocket): Unit {
    try {
        let buffer = Array<Byte>(1024, repeat: 0)

        while (true) {
            // Read data from socket
            let count = client.read(buffer)
            if (count <= 0) {
                println("Client disconnected")
                break
            }

            // Convert bytes to string and print
            let receivedData = buffer[0..count]
            let message = String.fromUtf8(receivedData)
            println("Received: ${message}")

            // Echo back to client
            client.write(receivedData)
            println("Echoed back to client")
        }
    } catch (exception: SocketException) {
        println("ERROR: ${exception.message}")
    } finally {
        client.close()
    }
}
