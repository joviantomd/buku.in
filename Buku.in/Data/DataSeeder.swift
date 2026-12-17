//
//  DataSeeder.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import Foundation
import SwiftData

@MainActor
struct DataSeeder {
    static func seedIfNeeded(context: ModelContext) {
        do {
            let categoryFetch = FetchDescriptor<Category>()
            let categoriesCount = try context.fetchCount(categoryFetch)
            
            guard categoriesCount == 0 else { return }
            
            // Seed categories
            let beras = Category(name: "Beras")
            let telur = Category(name: "Telur")
            let gas = Category(name: "Gas")
            let minyak = Category(name: "Minyak")
            
            context.insert(beras)
            context.insert(telur)
            context.insert(gas)
            context.insert(minyak)
            
            // Seed products
            let products = [
                Product(name: "Dua Merpati", unit: "pcs", price: 15000, stock: 24, category: beras),
                Product(name: "Ramos", unit: "sak", price: 58000, stock: 32, category: beras),
                Product(name: "Pandan Wangi", unit: "sak", price: 75000, stock: 20, category: beras),
                
                Product(name: "Telur Ayam Negeri", unit: "baki", price: 28000, stock: 60, category: telur),
                Product(name: "Telur Bebek Asin", unit: "butir", price: 24000, stock: 36, category: telur),
                
                Product(name: "Bright Gas 3 kg", unit: "tabung", price: 23000, stock: 40, category: gas),
                Product(name: "Bright Gas 12 kg", unit: "tabung", price: 158000, stock: 12, category: gas),
                
                Product(name: "Bimoli Klasik", unit: "pcs", price: 18500, stock: 72, category: minyak),
                Product(name: "Sania", unit: "pcs", price: 17000, stock: 60, category: minyak)
            ]
            
            for product in products {
                context.insert(product)
            }
            
            // Seed sample past transactions
            let calendar = Calendar.current
            
            let t1 = Transaction(transactionNumber: 1, createdAt: calendar.date(byAdding: .day, value: -2, to: Date()) ?? Date())
            context.insert(t1)
            let ti1 = TransactionItem(productName: "Dua Merpati", productUnit: "pcs", pricePerUnit: 15000, quantity: 2, transaction: t1)
            let ti2 = TransactionItem(productName: "Bright Gas 3 kg", productUnit: "tabung", pricePerUnit: 23000, quantity: 1, transaction: t1)
            context.insert(ti1)
            context.insert(ti2)
            
            let t2 = Transaction(transactionNumber: 2, createdAt: calendar.date(byAdding: .day, value: -5, to: Date()) ?? Date())
            context.insert(t2)
            let ti3 = TransactionItem(productName: "Telur Ayam Negeri", productUnit: "baki", pricePerUnit: 28000, quantity: 3, transaction: t2)
            context.insert(ti3)
            
            let t3 = Transaction(transactionNumber: 3, createdAt: calendar.date(byAdding: .day, value: -12, to: Date()) ?? Date())
            context.insert(t3)
            let ti4 = TransactionItem(productName: "Sania", productUnit: "pcs", pricePerUnit: 17000, quantity: 4, transaction: t3)
            let ti5 = TransactionItem(productName: "Dua Merpati", productUnit: "pcs", pricePerUnit: 15000, quantity: 1, transaction: t3)
            context.insert(ti4)
            context.insert(ti5)
            
            let t4 = Transaction(transactionNumber: 4, createdAt: calendar.date(byAdding: .day, value: -25, to: Date()) ?? Date())
            context.insert(t4)
            let ti6 = TransactionItem(productName: "Bright Gas 12 kg", productUnit: "tabung", pricePerUnit: 158000, quantity: 1, transaction: t4)
            context.insert(ti6)
            
            try context.save()
        } catch {
            print("Failed to seed database: \(error)")
        }
    }
}
