//
//  SymbolRowView.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import SwiftUI

struct SymbolRowView: View {
    let symbol: StockSymbol
    let flashDirection: PriceDirection?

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

            Spacer(minLength: 8)

            // Price + indicator
            VStack(alignment: .trailing, spacing: 3) {
                Text(formattedPrice)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .foregroundStyle(flashDirection != nil ? flashPriceColor : .primary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(flashDirection != nil ? flashPriceColor.opacity(0.15) : .clear)
                    )
                    .animation(.easeOut(duration: 0.25), value: flashDirection?.rawValue)

                changeLabel
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - Subviews

    private var changeLabel: some View {
        HStack(spacing: 2) {
            Image(systemName: directionIcon)
                .font(.system(size: 8, weight: .bold))
            Text(changeText)
                .font(.caption2)
                .fontWeight(.medium)
                .monospacedDigit()
        }
        .foregroundStyle(directionColor)
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(
            Capsule()
                .fill(directionColor.opacity(0.12))
        )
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

    private var directionIcon: String {
        switch symbol.priceDirection {
        case .up: return "arrowtriangle.up.fill"
        case .down: return "arrowtriangle.down.fill"
        case .unchanged: return "minus"
        }
    }

    private var directionColor: Color {
        switch symbol.priceDirection {
        case .up: return .green
        case .down: return .red
        case .unchanged: return .secondary
        }
    }

    private var flashPriceColor: Color {
        guard let direction = flashDirection else { return .clear }
        switch direction {
        case .up: return .green
        case .down: return .red
        case .unchanged: return .clear
        }
    }

    private var symbolColor: Color {
        let colors: [Color] = [.blue, .purple, .orange, .teal, .indigo, .pink, .cyan, .mint]
        let index = abs(symbol.symbol.hashValue) % colors.count
        return colors[index]
    }
}
