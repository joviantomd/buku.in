//
//  Category.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import Foundation
import SwiftData

@Model
final class Category {
    @Attribute(.unique) var id: UUID
    var name: String
    
    @Relationship(deleteRule: .nullify, inverse: \Product.category)
    var products: [Product]?
    
    init(id: UUID = UUID(), name: String, products: [Product]? = []) {
        self.id = id
        self.name = name
        self.products = products
    }
}
