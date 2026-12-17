//
//  CheckoutView.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI
import SwiftData

struct CheckoutView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Binding var cart: [Product: Int]
    @Binding var path: NavigationPath
    var onTransactionSaved: () -> Void
    
    @State private var isShowingSuccess = false
    @State private var savedTransactionDetails: (items: Int, total: Int)? = nil
    
    @Query(sort: \Transaction.transactionNumber, order: .forward) private var allTransactions: [Transaction]
    
    private var sortedCartItems: [(product: Product, quantity: Int)] {
        cart.map { ($0.key, $0.value) }.sorted { $0.product.name < $1.product.name }
    }
    
    private var totalItems: Int {
        cart.values.reduce(0, +)
    }
    
    private var totalAmount: Int {
        cart.reduce(0) { sum, item in
            sum + (item.key.price * item.value)
        }
    }
    
    private func saveTransaction() {
        guard !cart.isEmpty else { return }
        
        let nextNumber = (allTransactions.last?.transactionNumber ?? 0) + 1
        
        let transaction = Transaction(transactionNumber: nextNumber, createdAt: Date())
        modelContext.insert(transaction)
        
        var transactionItems: [TransactionItem] = []
        
        for (product, quantity) in cart {
            // Deduct stock
            product.stock = max(0, product.stock - quantity)
            
            // Create snapshot transaction item
            let item = TransactionItem(
                productName: product.name,
                productUnit: product.unit,
                pricePerUnit: product.price,
                quantity: quantity,
                transaction: transaction
            )
            modelContext.insert(item)
            transactionItems.append(item)
        }
        
        transaction.items = transactionItems
        
        do {
            try modelContext.save()
            savedTransactionDetails = (items: totalItems, total: totalAmount)
            isShowingSuccess = true
        } catch {
            print("Failed to save transaction: \(error)")
        }
    }
    
    private func sanitizeCart() {
        for product in cart.keys {
            if product.modelContext == nil {
                cart.removeValue(forKey: product)
            } else if product.stock <= 0 {
                cart.removeValue(forKey: product)
            } else if let qty = cart[product], qty > product.stock {
                cart[product] = product.stock
            }
        }
        if cart.isEmpty {
            path = NavigationPath()
        }
    }
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack {
                // Checkout List
                List {
                    Section {
                        ForEach(sortedCartItems, id: \.product.id) { item in
                            CheckoutProductRow(item: item, cart: $cart, path: $path)
                        }
                    } header: {
                        Text("Daftar Belanja")
                    }
                    
                    // Transaction Summary section
                    Section {
                        HStack {
                            Text("Total Item")
                                .font(.body)
                            Spacer()
                            Text("\(totalItems) items")
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }
                        
                        HStack {
                            Text("Total Transaksi")
                                .font(.body.weight(.semibold))
                            Spacer()
                            Text(totalAmount.formattedRupiah)
                                .font(.body.bold())
                                .foregroundStyle(.blue)
                        }
                    } header: {
                        Text("Ringkasan Pembayaran")
                    }
                }
                .listStyle(.insetGrouped)
                
                // Save Transaction Button (HIG Large Prominent style)
                Button(action: saveTransaction) {
                    Text("Save Transaction")
                        .font(.system(.headline, design: .default).bold())
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(cart.isEmpty)
                .padding()
            }
            
            // Pop-up Success Overlay (Transaction Recorded)
            if isShowingSuccess {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                
                VStack(spacing: 24) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.largeTitle.bold())
                        .imageScale(.large)
                        .foregroundStyle(.green)
                    
                    VStack(spacing: 8) {
                        Text("Transaction Recorded")
                            .font(.title2.bold())
                        
                        Text("Transaksi berhasil disimpan ke dalam riwayat penjualan.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                    }
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Total Item")
                                .font(.body)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(savedTransactionDetails?.items ?? 0) items")
                                .font(.body.weight(.semibold))
                        }
                        
                        HStack {
                            Text("Total Transaksi")
                                .font(.body)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text((savedTransactionDetails?.total ?? 0).formattedRupiah)
                                .font(.body.bold())
                                .foregroundStyle(.blue)
                        }
                    }
                    .padding(.horizontal, 8)
                    
                    // New Transaction Button (HIG Large Prominent style)
                    Button {
                        isShowingSuccess = false
                        onTransactionSaved()
                        path = NavigationPath() // Reset path to pop all the way back to root
                    } label: {
                        Text("New Transaction")
                            .font(.system(.headline, design: .default).bold())
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding(24)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(radius: 20)
                .frame(maxWidth: 320)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationTitle("Transaction")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            sanitizeCart()
        }
    }
}

// MARK: - Checkout Product Row
struct CheckoutProductRow: View {
    let item: (product: Product, quantity: Int)
    @Binding var cart: [Product: Int]
    @Binding var path: NavigationPath
    
    @State private var inputString: String = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.name)
                    .font(.headline)
                Text("\(item.quantity) \(item.product.unit) x \(item.product.price.formattedRupiah)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Stepper in checkout
            HStack(spacing: 0) {
                Button {
                    if item.quantity <= 1 {
                        cart.removeValue(forKey: item.product)
                        if cart.isEmpty {
                            path = NavigationPath() // Reset path if cart is empty
                        }
                    } else {
                        cart[item.product] = item.quantity - 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.caption.bold())
                        .foregroundStyle(.primary)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.borderless)
                
                Divider()
                    .frame(height: 16)
                
                TextField("", text: $inputString)
                    .keyboardType(.numberPad)
                    .focused($isFocused)
                    .font(.body.bold())
                    .frame(width: 32)
                    .multilineTextAlignment(.center)
                    .onChange(of: inputString) { _, newValue in
                        let filtered = newValue.filter { $0.isNumber }
                        if filtered != newValue {
                            inputString = filtered
                        }
                        if let newQty = Int(filtered) {
                            if newQty > 0 {
                                let clampedQty = min(newQty, item.product.stock)
                                if clampedQty != item.quantity {
                                    cart[item.product] = clampedQty
                                }
                            }
                        }
                    }
                    .onChange(of: isFocused) { _, newValue in
                        if !newValue { // Lost focus
                            if inputString.isEmpty || Int(inputString) == 0 {
                                cart[item.product] = 1
                                inputString = "1"
                            } else {
                                inputString = String(item.quantity)
                            }
                        }
                    }
                
                Divider()
                    .frame(height: 16)
                
                Button {
                    if item.quantity < item.product.stock {
                        cart[item.product] = item.quantity + 1
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.caption.bold())
                        .foregroundStyle(item.quantity >= item.product.stock ? Color.secondary : .primary)
                        .frame(width: 28, height: 28)
                }
                .disabled(item.quantity >= item.product.stock)
                .buttonStyle(.borderless)
            }
            .background(Color(.systemGray6))
            .clipShape(Capsule())
            .onAppear {
                inputString = String(item.quantity)
            }
            .onChange(of: item.quantity) { _, newValue in
                if !isFocused {
                    inputString = String(newValue)
                }
            }
        }
        .padding(.vertical, 2)
    }
}
