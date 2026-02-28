//
//  SymbolDetailView.swift
//  PriceTracker
//
//  Created by Yasir Khan on 28/02/2026.
//

import SwiftUI

struct SymbolDetailView: View {
    let symbolId: String
    @EnvironmentObject private var viewModel: PriceFeedViewModel

    private var symbol: StockSymbol? {
        viewModel.symbol(for: symbolId)
    }

    var body: some View {
        Group {
            if let symbol = symbol {
                ScrollView {
                    VStack(spacing: 20) {
                        headerCard(symbol)
                        statsCard(symbol)
                        aboutCard(symbol)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                .background(Color(.systemGroupedBackground))
                .navigationTitle(symbol.symbol)
                .navigationBarTitleDisplayMode(.inline)
            } else {
                Text("Symbol not found")
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Header Card

    private func headerCard(_ symbol: StockSymbol) -> some View {
        VStack(spacing: 16) {
            // Symbol badge
            Text(String(symbol.symbol.prefix(2)))
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(symbolColor)
                )

            // Price
            Text(String(format: "$%.2f", symbol.price))
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .monospacedDigit()

            // Change badge
            changeBadge(symbol)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(cardBackground)
    }

    private func changeBadge(_ symbol: StockSymbol) -> some View {
        HStack(spacing: 4) {
            Image(systemName: directionIcon(symbol.priceDirection))
                .font(.system(size: 10, weight: .bold))

            if let previous = symbol.previousPrice {
                let change = symbol.price - previous
                let percent = (change / previous) * 100
                Text(String(format: "%+.2f (%+.2f%%)", change, percent))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            } else {
                Text("0.00 (0.00%)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
        }
        .foregroundStyle(directionColor(symbol.priceDirection))
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(directionColor(symbol.priceDirection).opacity(0.12))
        )
    }

    // MARK: - Stats Card

    private func statsCard(_ symbol: StockSymbol) -> some View {
        VStack(spacing: 0) {
            statRow(
                icon: "chart.line.uptrend.xyaxis",
                label: "Current Price",
                value: String(format: "$%.2f", symbol.price)
            )

            Divider().padding(.leading, 44)

            statRow(
                icon: "clock.arrow.circlepath",
                label: "Previous Price",
                value: symbol.previousPrice.map { String(format: "$%.2f", $0) } ?? "--"
            )

            Divider().padding(.leading, 44)

            statRow(
                icon: "arrow.up.arrow.down",
                label: "Direction",
                value: directionLabel(symbol.priceDirection)
            )
        }
        .background(cardBackground)
    }

    private func statRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(width: 24)

            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .monospacedDigit()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - About Card

    private func aboutCard(_ symbol: StockSymbol) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("About", systemImage: "info.circle")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)

            Text(symbol.companyDescription)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(cardBackground)
    }

    // MARK: - Shared Styles

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(Color(.secondarySystemGroupedBackground))
    }

    private var symbolColor: Color {
        let colors: [Color] = [.blue, .purple, .orange, .teal, .indigo, .pink, .cyan, .mint]
        let index = abs(symbolId.hashValue) % colors.count
        return colors[index]
    }

    private func directionIcon(_ direction: PriceDirection) -> String {
        switch direction {
        case .up: return "arrowtriangle.up.fill"
        case .down: return "arrowtriangle.down.fill"
        case .unchanged: return "minus"
        }
    }

    private func directionColor(_ direction: PriceDirection) -> Color {
        switch direction {
        case .up: return .green
        case .down: return .red
        case .unchanged: return .secondary
        }
    }

    private func directionLabel(_ direction: PriceDirection) -> String {
        switch direction {
        case .up: return "Rising"
        case .down: return "Falling"
        case .unchanged: return "Unchanged"
        }
    }
}

