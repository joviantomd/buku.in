//
//  Buku_inApp.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 17/06/26.
//

import SwiftUI
import SwiftData

@main
struct Buku_inApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .modelContainer(for: [Category.self, Product.self, Transaction.self, TransactionItem.self])
        }
    }
}

