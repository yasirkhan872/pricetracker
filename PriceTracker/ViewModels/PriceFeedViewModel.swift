//
//  PriceFeedViewModel.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import Foundation
import Combine

final class PriceFeedViewModel: ObservableObject {
    @Published private(set) var symbols: [StockSymbol] = []
    @Published private(set) var isConnected = false
    @Published var isFeedActive = false
    @Published private(set) var flashStates: [String: PriceDirection] = [:]

    let webSocketService: WebSocketService

    private var timer: AnyCancellable?
    private var cancellables = Set<AnyCancellable>()

    init(webSocketService: WebSocketService = WebSocketService()) {
        self.webSocketService = webSocketService
        self.symbols = StockSymbol.loadFromJSON().sorted { $0.price > $1.price }
        bindWebSocket()
    }

    // MARK: - Bindings

    private func bindWebSocket() {
        webSocketService.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                guard let self = self else { return }
                self.isConnected = connected
                if connected && self.isFeedActive && self.timer == nil {
                    self.startTimer()
                }
            }
            .store(in: &cancellables)

        webSocketService.receivedMessage
            .compactMap { text -> PriceUpdate? in
                guard let data = text.data(using: .utf8) else { return nil }
                return try? JSONDecoder().decode(PriceUpdate.self, from: data)
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                self?.applyPriceUpdate(update)
            }
            .store(in: &cancellables)
    }

    // MARK: - Feed Control

    func toggleFeed() {
        if isFeedActive {
            stopFeed()
        } else {
            startFeed()
        }
    }

    func startFeed() {
        isFeedActive = true
        webSocketService.connect()
        // Timer will start once the delegate confirms connection (see bindWebSocket)
    }

    func stopFeed() {
        timer?.cancel()
        timer = nil
        isFeedActive = false
        webSocketService.disconnect()
    }

    // MARK: - Price Generation & Sending

    private func startTimer() {
        timer = Timer.publish(every: 2.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.sendPriceUpdates()
            }
    }

    private func sendPriceUpdates() {
        guard isConnected else { return }

        let encoder = JSONEncoder()
        for symbol in symbols {
            let change = Double.random(in: -5.0...5.0)
            let newPrice = max(1.0, symbol.price + change)
            let roundedPrice = (newPrice * 100).rounded() / 100

            let update = PriceUpdate(symbol: symbol.symbol, price: roundedPrice)
            if let data = try? encoder.encode(update),
               let json = String(data: data, encoding: .utf8) {
                webSocketService.send(json)
            }
        }
    }

    // MARK: - Receiving & Applying Updates

    private func applyPriceUpdate(_ update: PriceUpdate) {
        guard let index = symbols.firstIndex(where: { $0.symbol == update.symbol }) else { return }

        var updated = symbols[index]
        updated.previousPrice = updated.price
        updated.price = update.price
        symbols[index] = updated

        let direction = updated.priceDirection
        if direction != .unchanged {
            flashStates[update.symbol] = direction
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.flashStates.removeValue(forKey: update.symbol)
            }
        }

        symbols.sort { $0.price > $1.price }
    }

    func symbol(for id: String) -> StockSymbol? {
        symbols.first { $0.id == id }
    }

    deinit {
        stopFeed()
    }
}
