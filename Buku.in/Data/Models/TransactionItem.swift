//
//  TransactionItem.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import Foundation
import SwiftData

@Model
final class TransactionItem {
    @Attribute(.unique) var id: UUID
    var productName: String
    var productUnit: String
    var pricePerUnit: Int
    var quantity: Int
    
    var transaction: Transaction?
    
    var subtotal: Int {
        pricePerUnit * quantity
    }
    
    init(id: UUID = UUID(), productName: String, productUnit: String, pricePerUnit: Int, quantity: Int, transaction: Transaction? = nil) {
        self.id = id
        self.productName = productName
        self.productUnit = productUnit
        self.pricePerUnit = pricePerUnit
        self.quantity = quantity
        self.transaction = transaction
    }
}
