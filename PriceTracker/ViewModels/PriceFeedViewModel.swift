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


    private var timer: AnyCancellable?
    private var cancellables = Set<AnyCancellable>()

    init() {
        self.symbols = StockSymbol.loadFromJSON().sorted { $0.price > $1.price }
    }

}
