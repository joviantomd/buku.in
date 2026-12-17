//
//  TransactionDetailView.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI
import SwiftData

struct TransactionDetailView: View {
    let transaction: Transaction
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Success Badge Header
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.largeTitle)
                        .imageScale(.large)
                        .foregroundStyle(.blue)
                    
                    Text("Transaction Recorded")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Nomor Struk: #\(transaction.transactionNumber)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text(transaction.createdAt, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 20)
                
                // Invoice / Receipt Card
                VStack(alignment: .leading, spacing: 16) {
                    Text("Detail Item")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        
                    Divider()
                    
                    if let items = transaction.items {
                        ForEach(items) { item in
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.productName)
                                        .font(.body)
                                        .fontWeight(.semibold)
                                    Text("\(item.quantity) \(item.productUnit) x \(item.pricePerUnit.formattedRupiah)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                Text(item.subtotal.formattedRupiah)
                                    .font(.body)
                                    .fontWeight(.bold)
                            }
                            
                            Divider()
                        }
                    }
                    
                    // Grand Total
                    HStack {
                        Text("Total Transaksi")
                            .font(.headline)
                            .fontWeight(.bold)
                        Spacer()
                        Text(transaction.total.formattedRupiah)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.blue)
                    }
                }
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                .padding(.horizontal)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Detail Transaksi")
        .navigationBarTitleDisplayMode(.inline)
    }
}
