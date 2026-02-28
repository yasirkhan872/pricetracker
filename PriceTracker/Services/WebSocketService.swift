//
//  WebSocketService.swift
//  PriceTracker
//
//  Created by Yasir Khan on 28/02/2026.
//

import Foundation
import Combine

final class WebSocketService: NSObject, ObservableObject, URLSessionWebSocketDelegate {
    @Published private(set) var isConnected = false

    let receivedMessage = PassthroughSubject<String, Never>()

    private var webSocketTask: URLSessionWebSocketTask?
    private let url = URL(string: "wss://ws.postman-echo.com/raw")!
    private lazy var session: URLSession = {
        URLSession(configuration: .default, delegate: self, delegateQueue: .main)
    }()
    private var pingTimer: AnyCancellable?

    override init() {
        super.init()
    }

    // MARK: - Public API

    func connect() {
        guard webSocketTask == nil else { return }
        let task = session.webSocketTask(with: url)
        webSocketTask = task
        task.resume()
        listenForMessages()
    }

    func disconnect() {
        stopPing()
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        DispatchQueue.main.async { [weak self] in
            self?.isConnected = false
        }
    }

    func send(_ message: String) {
        guard let task = webSocketTask, isConnected else { return }
        task.send(.string(message)) { [weak self] error in
            if let error = error {
                print("[WebSocket] Send error: \(error.localizedDescription)")
                self?.handleDisconnection()
            }
        }
    }

    // MARK: - URLSessionWebSocketDelegate

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol protocol: String?
    ) {
        isConnected = true
        startPing()
        print("[WebSocket] Connected")
    }

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        print("[WebSocket] Closed with code: \(closeCode)")
        handleDisconnection()
    }

    // MARK: - Private

    private func listenForMessages() {
        webSocketTask?.receive { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    DispatchQueue.main.async {
                        self.receivedMessage.send(text)
                    }
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        DispatchQueue.main.async {
                            self.receivedMessage.send(text)
                        }
                    }
                @unknown default:
                    break
                }
                self.listenForMessages()
            case .failure(let error):
                print("[WebSocket] Receive error: \(error.localizedDescription)")
                self.handleDisconnection()
            }
        }
    }

    private func startPing() {
        pingTimer = Timer.publish(every: 15.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.webSocketTask?.sendPing { error in
                    if let error = error {
                        print("[WebSocket] Ping failed: \(error.localizedDescription)")
                        self?.handleDisconnection()
                    }
                }
            }
    }

    private func stopPing() {
        pingTimer?.cancel()
        pingTimer = nil
    }

    private func handleDisconnection() {
        stopPing()
        webSocketTask = nil
        DispatchQueue.main.async { [weak self] in
            self?.isConnected = false
        }
    }
}
