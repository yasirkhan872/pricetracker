//
//  PriceFeedView.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import SwiftUI

struct PriceFeedView: View {
    @EnvironmentObject private var viewModel: PriceFeedViewModel
    @AppStorage("appTheme") private var appTheme: String = AppTheme.system.rawValue

    var body: some View {
        List {
            ForEach(viewModel.symbols) { symbol in
                NavigationLink(value: symbol.id) {
                    SymbolRowView(
                        symbol: symbol,
                        flashDirection: viewModel.flashStates[symbol.symbol]
                    )
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
        }
        .listStyle(.plain)
        .navigationTitle("Price Tracker")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                connectionIndicator
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                themeMenu
                feedToggleButton
            }
        }
    }

    private var connectionIndicator: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(viewModel.isConnected ? .green : .red)
                .frame(width: 10, height: 10)
            Text(viewModel.isConnected ? "Live" : "Offline")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .fixedSize()
    }

    private var themeMenu: some View {
        Menu {
            ForEach(AppTheme.allCases) { theme in
                Button {
                    appTheme = theme.rawValue
                } label: {
                    Label(theme.label, systemImage: theme.icon)
                }
            }
        } label: {
            let current = AppTheme(rawValue: appTheme) ?? .system
            Image(systemName: current.icon)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
    }

    private var feedToggleButton: some View {
        Button {
            viewModel.toggleFeed()
        } label: {
            Text(viewModel.isFeedActive ? "Stop" : "Start")
                .font(.subheadline)
                .fontWeight(.semibold)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(viewModel.isFeedActive ? Color.red.opacity(0.12) : Color.green.opacity(0.12))
                )
                .foregroundStyle(viewModel.isFeedActive ? .red : .green)
        }
    }
}
