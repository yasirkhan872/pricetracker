//
//  SymbolRowView.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import SwiftUI

struct SymbolRowView: View {
    let symbol: StockSymbol

    var body: some View {
        HStack(spacing: 12) {
            // Symbol badge
            Text(String(symbol.symbol.prefix(2)))
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(symbolColor)
                )

            // Name + description
            VStack(alignment: .leading, spacing: 3) {
                Text(symbol.symbol)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                if !symbol.companyDescription.isEmpty {
                    Text(symbol.companyDescription)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - Computed

    private var formattedPrice: String {
        String(format: "$%.2f", symbol.price)
    }

    private var changeText: String {
        guard let previous = symbol.previousPrice else { return "0.00" }
        let change = symbol.price - previous
        return String(format: "%+.2f", change)
    }

    private var symbolColor: Color {
        let colors: [Color] = [.blue, .purple, .orange, .teal, .indigo, .pink, .cyan, .mint]
        let index = abs(symbol.symbol.hashValue) % colors.count
        return colors[index]
    }
}
