//
//  PriceTrackerApp.swift
//  PriceTracker
//
//  Created by Yasir Khan on 27/02/2026.
//

import SwiftUI

@main
struct PriceTrackerApp: App {
    @StateObject private var viewModel = PriceFeedViewModel()
    @State private var navigationPath = NavigationPath()
    
    var body: some Scene {
        WindowGroup {
            ContentView(navigationPath: $navigationPath)
                .environmentObject(viewModel)
        }
    }
}
