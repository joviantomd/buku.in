//
//  Extensions.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import Foundation

extension Int {
    var formattedRupiah: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "IDR"
        formatter.currencySymbol = "Rp "
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = "."
        formatter.decimalSeparator = ","
        return formatter.string(from: NSNumber(value: self)) ?? "Rp \(self)"
    }
}
