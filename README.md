# Buku.in

An iOS point-of-sale (POS) and inventory tracking app for small businesses built with SwiftUI, SwiftData, and Swift Charts.

## Features

- **Inventory Management:** Create, edit, search, filter, and delete products and categories using modal sheets, with automatic filter cleanup when categories are removed.
- **Sales & Checkout:** Browse products by category, manage a shopping cart, and record completed sales transactions.
- **Sales Summary & History:** Track revenue and transaction metrics with Swift Charts across daily, weekly, monthly, and custom date ranges, plus full transaction history and detail views.
- **Local Persistence:** Stores relational `Category`, `Product`, `Transaction`, and `TransactionItem` models locally with SwiftData and sample seeding for previews and first-time setup.

## Tech Stack

- **UI:** SwiftUI, `NavigationPath`
- **Persistence:** SwiftData (`@Model`, `@Query`)
- **Charts:** Swift Charts

## Project Structure

```text
Buku.in/
├── Buku_inApp.swift
├── Data/
│   ├── DataSeeder.swift
│   ├── PreviewContainer.swift
│   └── Models/
│       ├── Category.swift
│       ├── Product.swift
│       ├── Transaction.swift
│       └── TransactionItem.swift
├── Utilities/
│   └── Extensions.swift
└── Views/
    ├── MainTabView.swift
    ├── Inventory/
    │   ├── ProductsView.swift
    │   ├── AddEditProductSheet.swift
    │   └── AddEditCategorySheet.swift
    ├── Sales/
    │   ├── SalesView.swift
    │   └── CheckoutView.swift
    └── Summary/
        ├── SummaryView.swift
        ├── SummaryDatePickerSheets.swift
        ├── HistoryView.swift
        └── TransactionDetailView.swift
```

## Running the Project

1. Open `Buku.in.xcodeproj` in Xcode.
2. Select an iOS Simulator or physical device.
3. Press `Cmd + R` to build and run.
