//
//  StockSymbol.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import Foundation

enum PriceDirection: String, Codable {
    case up
    case down
    case unchanged
}

struct StockSymbol: Identifiable, Hashable, Decodable {
    let id: String
    let symbol: String
    let companyDescription: String
    var price: Double
    var previousPrice: Double?

    var priceDirection: PriceDirection {
        guard let previous = previousPrice else { return .unchanged }
        if price > previous { return .up }
        if price < previous { return .down }
        return .unchanged
    }

    enum CodingKeys: String, CodingKey {
        case symbol
        case companyDescription
        case price
    }

    init(id: String, symbol: String, companyDescription: String, price: Double, previousPrice: Double? = nil) {
        self.id = id
        self.symbol = symbol
        self.companyDescription = companyDescription
        self.price = price
        self.previousPrice = previousPrice
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let symbol = try container.decode(String.self, forKey: .symbol)
        self.id = symbol
        self.symbol = symbol
        self.companyDescription = try container.decode(String.self, forKey: .companyDescription)
        self.price = try container.decode(Double.self, forKey: .price)
        self.previousPrice = nil
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: StockSymbol, rhs: StockSymbol) -> Bool {
        lhs.id == rhs.id
    }
}

struct PriceUpdate: Codable {
    let symbol: String
    let price: Double
}

extension StockSymbol {
    static func loadFromJSON() -> [StockSymbol] {
        guard let url = Bundle.main.url(forResource: "symbols", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let symbols = try? JSONDecoder().decode([StockSymbol].self, from: data) else {
            print("[StockSymbol] Failed to load symbols.json from bundle")
            return []
        }
        return symbols
    }
}

