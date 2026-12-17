//
//  PreviewContainer.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import Foundation
import SwiftData

@MainActor
struct PreviewContainer {
    static let container: ModelContainer = {
        do {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(
                for: Category.self, Product.self, Transaction.self, TransactionItem.self,
                configurations: config
            )
            
            // Seed sample data in preview container for live canvas editing
            DataSeeder.seedIfNeeded(context: container.mainContext)
            
            return container
        } catch {
            fatalError("Failed to create Preview ModelContainer: \(error)")
        }
    }()
}
