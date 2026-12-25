import Testing
import Foundation
import SyzygyFoundation
import SyzygyFoundationTesting

@Suite struct MockWebSocketProviderTests {
    private let url = URL(string: "wss://example.com/socket")!

    // websocket.mock: state goes disconnected->connected->disconnected
    @Test func stateTransitionsAreReadableAndObservable() async throws {
        let socket = MockWebSocketProvider()
        #expect(await socket.connectionState == .disconnected)
        let states = await socket.connectionStates()
        try await socket.connect(to: url)
        #expect(await socket.connectionState == .connected)
        await socket.disconnect()
        #expect(await socket.connectionState == .disconnected)
        await socket.dispose()
        var observed: [WebSocketConnectionState] = []
        for await state in states { observed.append(state) }
        #expect(observed == [.disconnected, .connecting, .connected, .disconnected])
    }

    // websocket.mock: send before connect fails
    @Test func sendBeforeConnectFails() async {
        let socket = MockWebSocketProvider()
        await #expect(throws: WebSocketError.notConnected) { try await socket.send(text: "a") }
        await #expect(throws: WebSocketError.notConnected) { try await socket.send(data: Data([1])) }
    }

    // websocket.mock: connect after dispose fails
    @Test func connectAfterDisposeFails() async {
        let socket = MockWebSocketProvider()
        await socket.dispose()
        await #expect(throws: WebSocketError.notConnected) { try await socket.connect(to: url) }
        var messages = await socket.messages().makeAsyncIterator()
        #expect(await messages.next() == nil)
    }

    @Test func recordsSentAndStreamsReceivedMessages() async throws {
        let socket = MockWebSocketProvider()
        try await socket.connect(to: url)
        let messages = await socket.messages()
        try await socket.send(text: "out")
        try await socket.send(data: Data([1]))
        await socket.receive(.text("in"))
        await socket.receive(.data(Data([2])))
        await socket.dispose()
        var received: [WebSocketMessage] = []
        for await message in messages { received.append(message) }
        #expect(received == [.text("in"), .data(Data([2]))])
        #expect(await socket.sentMessages == [.text("out"), .data(Data([1]))])
    }

    @Test func messageStreamStaysOpenAcrossDisconnect() async throws {
        let socket = MockWebSocketProvider()
        try await socket.connect(to: url)
        let messages = await socket.messages()
        await socket.receive(.text("first"))
        await socket.disconnect()
        try await socket.connect(to: url)
        await socket.receive(.text("second"))
        await socket.dispose()
        var received: [WebSocketMessage] = []
        for await message in messages { received.append(message) }
        #expect(received == [.text("first"), .text("second")])
    }

    @Test func notConnectedErrorUsesNetworkUnavailableCode() {
        #expect(WebSocketError.notConnected.code == .networkUnavailable)
    }

    @Test func binaryMessagesFiltersOutText() async throws {
        let socket = MockWebSocketProvider()
        try await socket.connect(to: url)
        let binary = await socket.binaryMessages()
        await socket.receive(.text("in"))
        await socket.receive(.data(Data([2])))
        await socket.dispose()
        var received: [Data] = []
        for await data in binary { received.append(data) }
        #expect(received == [Data([2])])
    }

    @Test func connectFailureThrowsAndStaysDisconnected() async {
        let socket = MockWebSocketProvider()
        await socket.failConnections(with: SyzygyFoundationError.network(underlying: nil))
        await #expect(throws: SyzygyFoundationError.self) { try await socket.connect(to: url) }
        #expect(await socket.connectionState == .disconnected)
    }
}
