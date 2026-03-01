//
//  ContentView.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: PriceFeedViewModel
    @Binding var navigationPath: NavigationPath

    var body: some View {
        NavigationStack(path: $navigationPath) {
            PriceFeedView()
                .navigationDestination(for: String.self) { symbolId in
                    SymbolDetailView(symbolId: symbolId)
                }
        }
    }
}


#Preview {
    ContentView(navigationPath: .constant(.init()))
}
