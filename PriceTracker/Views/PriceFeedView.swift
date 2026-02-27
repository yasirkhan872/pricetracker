//
//  PriceFeedView.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import SwiftUI

struct PriceFeedView: View {
    @EnvironmentObject private var viewModel: PriceFeedViewModel

    var body: some View {
        List {
            ForEach(viewModel.symbols) { symbol in
                NavigationLink(value: symbol.id) {
                    SymbolRowView(
                        symbol: symbol
                    )
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
        }
        .listStyle(.plain)
        .navigationTitle("Price Tracker")
    }

}
