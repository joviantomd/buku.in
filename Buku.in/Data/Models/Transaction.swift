//
//  Transaction.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import Foundation
import SwiftData

@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var transactionNumber: Int
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade, inverse: \TransactionItem.transaction)
    var items: [TransactionItem]?
    
    var total: Int {
        guard let items = items else { return 0 }
        return items.reduce(0) { $0 + $1.subtotal }
    }
    
    init(id: UUID = UUID(), transactionNumber: Int, createdAt: Date = Date(), items: [TransactionItem]? = []) {
        self.id = id
        self.transactionNumber = transactionNumber
        self.createdAt = createdAt
        self.items = items
    }
}
