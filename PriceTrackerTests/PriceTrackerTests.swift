//
//  PriceTrackerTests.swift
//  PriceTrackerTests
//
//  Created by Yasir Khan on 27/02/2026.
//

import XCTest
import Combine
@testable import PriceTracker

final class PriceFeedViewModelTests: XCTestCase {
    var viewModel: PriceFeedViewModel!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        viewModel = PriceFeedViewModel()
        cancellables = []
    }

    override func tearDown() {
        viewModel.stopFeed()
        viewModel = nil
        cancellables = nil
        super.tearDown()
    }

    func testInitialSymbolCount() {
        XCTAssertEqual(viewModel.symbols.count, 25)
    }

    func testInitialSortOrder() {
        for i in 0..<viewModel.symbols.count - 1 {
            XCTAssertGreaterThanOrEqual(
                viewModel.symbols[i].price,
                viewModel.symbols[i + 1].price,
                "Symbols should be sorted by price descending"
            )
        }
    }

    func testInitialFeedState() {
        XCTAssertFalse(viewModel.isFeedActive)
        XCTAssertFalse(viewModel.isConnected)
    }

    func testToggleFeedStartsAndStops() {
        viewModel.toggleFeed()
        XCTAssertTrue(viewModel.isFeedActive)

        viewModel.toggleFeed()
        XCTAssertFalse(viewModel.isFeedActive)
    }

    func testSymbolLookup() {
        let apple = viewModel.symbol(for: "AAPL")
        XCTAssertNotNil(apple)
        XCTAssertEqual(apple?.symbol, "AAPL")

        let unknown = viewModel.symbol(for: "UNKNOWN")
        XCTAssertNil(unknown)
    }

    func testAllSymbolsHaveDescriptions() {
        for symbol in viewModel.symbols {
            XCTAssertFalse(symbol.companyDescription.isEmpty, "\(symbol.symbol) should have a description")
        }
    }

    func testPriceDirectionUp() {
        var symbol = StockSymbol(
            id: "TEST", symbol: "TEST",
            companyDescription: "Test", price: 100.0, previousPrice: 90.0
        )
        XCTAssertEqual(symbol.priceDirection, .up)

        symbol.previousPrice = 100.0
        XCTAssertEqual(symbol.priceDirection, .unchanged)
    }

    func testPriceDirectionDown() {
        let symbol = StockSymbol(
            id: "TEST", symbol: "TEST",
            companyDescription: "Test", price: 80.0, previousPrice: 90.0
        )
        XCTAssertEqual(symbol.priceDirection, .down)
    }

    func testPriceDirectionNoPrevious() {
        let symbol = StockSymbol(
            id: "TEST", symbol: "TEST",
            companyDescription: "Test", price: 100.0
        )
        XCTAssertEqual(symbol.priceDirection, .unchanged)
    }

    func testFlashStatesInitiallyEmpty() {
        XCTAssertTrue(viewModel.flashStates.isEmpty)
    }
}
