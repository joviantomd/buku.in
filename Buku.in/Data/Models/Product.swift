//
//  Product.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import Foundation
import SwiftData

@Model
final class Product {
    @Attribute(.unique) var id: UUID
    var name: String
    var unit: String
    var price: Int
    var stock: Int
    var createdAt: Date
    
    var category: Category?
    
    init(id: UUID = UUID(), name: String, unit: String, price: Int, stock: Int, createdAt: Date = Date(), category: Category? = nil) {
        self.id = id
        self.name = name
        self.unit = unit
        self.price = price
        self.stock = stock
        self.createdAt = createdAt
        self.category = category
    }
}
