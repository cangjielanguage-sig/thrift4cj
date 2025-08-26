package thrift4cj_tutorial

import std.net.TcpSocket

func runClient(host: String, port: UInt16): Unit {
    println("Run client to ${host} on port ${port}")

    try (socket = TcpSocket(host, port)) {
        socket.connect()

        while (true) {
            print("Enter text to send to socket:")
            let text = readln()
            if (text.size == 0) {
                break
            }

            // Convert string to bytes and send to socket
            let textBytes = text.toArray()
            socket.write(textBytes)
            println("Sent: ${text}")

            // Read response from socket and display it
            let responseBuffer = Array<Byte>(1024, repeat: 0)
            let responseCount = socket.read(responseBuffer)
            if (responseCount > 0) {
                let responseData = responseBuffer[0..responseCount]
                let responseMessage = String.fromUtf8(responseData)
                println("Server echoed: ${responseMessage}")
            }
        }
    }
}
