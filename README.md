# PriceTracker

A real-time stock price tracking iOS app built with SwiftUI, Combine, and WebSockets. The app displays live price feeds for 25 popular stock symbols with animated price change indicators, detailed symbol views, and theme customization.

## Features

### Real-Time Price Feed
- Live price updates every 2 seconds via WebSocket connection (`wss://ws.postman-echo.com/raw`)
- Automatic reconnection handling with a 15-second heartbeat ping
- Connection status indicator — green "Live" badge when connected, red "Offline" when disconnected
- Start/Stop toggle to control the feed

### Price Change Tracking
- Compares current price against previous price to determine direction
- Visual indicators: green arrow (up), red arrow (down), gray minus (unchanged)
- Flash animation on price change — a 1-second colored highlight on the affected row
- Symbols automatically re-sorted by price in descending order after each update

### Symbol Detail View
- Color-coded symbol badge (first 2 letters)
- Large current price display
- Change badge showing absolute and percentage change
- Stats card with current price, previous price, and direction
- About section with company description

### Theme Support
- Three modes: System, Light, and Dark
- Accessible via toolbar menu with SF Symbol icons
- Persisted across sessions using `@AppStorage` (UserDefaults)

### Deep Linking & Navigation
- `NavigationStack`-based navigation with programmatic deep link support
- Tap any symbol row to navigate to its detail view
- Navigation path managed at the app root for deep link handling

## Architecture

The project follows the **MVVM** (Model-View-ViewModel) pattern.

```
PriceTracker/
├── App/
│   └── PriceTrackerApp.swift          # Entry point, deep link handling, theme
├── Views/
│   ├── ContentView.swift              # Navigation root
│   ├── PriceFeedView.swift            # Main list with toolbar controls
│   ├── SymbolRowView.swift            # Stock row cell component
│   └── SymbolDetailView.swift         # Detail screen
├── ViewModels/
│   └── PriceFeedViewModel.swift       # State management & business logic
├── Models/
│   ├── StockSymbol.swift              # Stock data model & price direction
│   └── AppTheme.swift                 # Theme enum (system/light/dark)
├── Services/
│   └── WebSocketService.swift         # WebSocket connection & messaging
└── Resources/
    └── symbols.json                   # 25 stock symbols with metadata
```

### Data Flow

```
User taps "Start"
  → ViewModel starts feed
    → WebSocketService connects
      → Timer generates random price changes (±$5) every 2s
        → Updates sent as JSON via WebSocket
          → Echo server returns data
            → ViewModel applies update, re-sorts, triggers flash animation
              → SwiftUI re-renders via @Published bindings
```

## Tracked Symbols

AAPL, GOOG, TSLA, AMZN, MSFT, NVDA, META, NFLX, AMD, INTC, CRM, ORCL, ADBE, PYPL, SHOP, SQ, UBER, LYFT, SNAP, PINS, ROKU, ZM, COIN, PLTR, RIVN

Each symbol includes a company description and initial price loaded from `symbols.json`.

## Tech Stack

| Technology | Purpose |
|---|---|
| SwiftUI | UI framework |
| Combine | Reactive state management & event streams |
| URLSessionWebSocketTask | Native WebSocket communication |
| XCTest | Unit testing |

No external dependencies — built entirely with Apple's native frameworks.

## Tests

The test suite (`PriceTrackerTests`) covers:

- Initial symbol loading (25 symbols from JSON)
- Descending price sort order
- Feed state management (start/stop toggle)
- Symbol lookup by ID
- Price direction logic (up, down, unchanged)
- Flash state initialization
- Symbol data validation (all descriptions non-empty)

Run tests in Xcode with `Cmd + U`.

## Requirements

- iOS 16.0+
- Xcode 15+
- Swift 5.9+
