//
//  SalesView.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI
import SwiftData

enum SalesRoute: Hashable {
    case checkout
}

struct SalesView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \Product.name) private var products: [Product]
    
    @State private var searchText = ""
    @State private var selectedCategory: Category?
    @State private var cart: [Product: Int] = [:]
    @State private var path = NavigationPath()
    
    // Seed initial data if database is empty
    private func seedData() {
        DataSeeder.seedIfNeeded(context: modelContext)
    }
    
    private func sanitizeCart() {
        if let selCat = selectedCategory, !categories.contains(where: { $0.id == selCat.id }) {
            selectedCategory = nil
        }
        
        let existingProductIDs = Set(products.map { $0.id })
        for product in cart.keys {
            if !existingProductIDs.contains(product.id) {
                cart.removeValue(forKey: product)
            } else if product.stock <= 0 {
                cart.removeValue(forKey: product)
            } else if let qty = cart[product], qty > product.stock {
                cart[product] = product.stock
            }
        }
    }
    
    // Show catalog items that are NOT currently in the cart
    private var filteredProducts: [Product] {
        products.filter { product in
            let matchesCategory = selectedCategory == nil || product.category?.id == selectedCategory?.id
            let matchesSearch = searchText.isEmpty || product.name.localizedCaseInsensitiveContains(searchText)
            let notInCart = cart[product] == nil
            return matchesCategory && matchesSearch && notInCart
        }
    }
    
    private var cartProducts: [Product] {
        cart.keys.sorted { $0.name < $1.name }
    }
    
    private var cartItemsCount: Int {
        cart.values.reduce(0, +)
    }
    
    private var cartTotal: Int {
        cart.reduce(0) { sum, item in
            sum + (item.key.price * item.value)
        }
    }
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 16) {
                    // Category Chips (No "Semua", toggle acts as filter)
                    if !categories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(categories) { category in
                                    Button {
                                        if selectedCategory?.id == category.id {
                                            selectedCategory = nil
                                        } else {
                                            selectedCategory = category
                                        }
                                    } label: {
                                        Text(category.name)
                                            .font(.subheadline.weight(.medium))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(selectedCategory?.id == category.id ? Color.blue : Color(.secondarySystemGroupedBackground))
                                            .foregroundStyle(selectedCategory?.id == category.id ? .white : .primary)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Product List with dynamic Sections
                    if filteredProducts.isEmpty && cart.isEmpty {
                        VStack(spacing: 12) {
                            Spacer()
                            Image(systemName: "square.dashed")
                                .font(.title)
                                .foregroundStyle(.secondary)
                            Text("Tidak ada produk ditemukan")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            Text("Tambahkan produk di menu Inventory atau sesuaikan kata kunci pencarian Anda.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        List {
                            // Section 1: Selected Items (Keranjang Belanja)
                            if !cart.isEmpty {
                                Section("Barang Terpilih") {
                                    ForEach(cartProducts) { product in
                                        ProductSalesRow(
                                            product: product,
                                            quantity: cart[product] ?? 0,
                                            onAdd: {
                                                cart[product] = 1
                                            },
                                            onIncrease: {
                                                if let qty = cart[product], qty < product.stock {
                                                    cart[product] = qty + 1
                                                }
                                            },
                                            onDecrease: {
                                                if let qty = cart[product] {
                                                    if qty <= 1 {
                                                        cart.removeValue(forKey: product)
                                                    } else {
                                                        cart[product] = qty - 1
                                                    }
                                                }
                                            },
                                            onChangeQuantity: { newQty in
                                                if newQty <= 0 {
                                                    cart.removeValue(forKey: product)
                                                } else {
                                                    cart[product] = min(newQty, product.stock)
                                                }
                                            }
                                        )
                                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                                    }
                                }
                            }
                            
                            // Section 2: Catalog list (Items NOT in the cart)
                            if !filteredProducts.isEmpty {
                                Section("Daftar Produk") {
                                    ForEach(filteredProducts) { product in
                                        ProductSalesRow(
                                            product: product,
                                            quantity: cart[product] ?? 0,
                                            onAdd: {
                                                cart[product] = 1
                                            },
                                            onIncrease: {
                                                if let qty = cart[product], qty < product.stock {
                                                    cart[product] = qty + 1
                                                }
                                            },
                                            onDecrease: {
                                                if let qty = cart[product] {
                                                    if qty <= 1 {
                                                        cart.removeValue(forKey: product)
                                                    } else {
                                                        cart[product] = qty - 1
                                                    }
                                                }
                                            },
                                            onChangeQuantity: { newQty in
                                                if newQty <= 0 {
                                                    cart.removeValue(forKey: product)
                                                } else {
                                                    cart[product] = min(newQty, product.stock)
                                                }
                                            }
                                        )
                                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                                    }
                                }
                            }
                        }
                        .listStyle(.insetGrouped)
                    }
                }
                
                // Floating Cart Bar (Native layout overlay)
                if cartItemsCount > 0 {
                    VStack {
                        Spacer()
                        
                        Button {
                            path.append(SalesRoute.checkout)
                        } label: {
                            HStack {
                                HStack(spacing: 6) {
                                    Image(systemName: "cart.fill")
                                    Text("\(cartItemsCount) Items")
                                }
                                .font(.body.bold())
                                
                                Spacer()
                                
                                Text(cartTotal.formattedRupiah)
                                    .font(.body.bold())
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .frame(height: 54)
                            .background(Color.blue)
                            .clipShape(Capsule())
                            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 16)
                    }
                }
            }
            .navigationTitle("Sales")
            .searchable(text: $searchText, prompt: "Search products")
            .navigationDestination(for: SalesRoute.self) { route in
                switch route {
                case .checkout:
                    CheckoutView(cart: $cart, path: $path, onTransactionSaved: {
                        cart.removeAll()
                    })
                }
            }
            .onAppear {
                seedData()
                sanitizeCart()
            }
        }
    }
}

// MARK: - Product Sales Row
struct ProductSalesRow: View {
    let product: Product
    let quantity: Int
    var onAdd: () -> Void
    var onIncrease: () -> Void
    var onDecrease: () -> Void
    var onChangeQuantity: (Int) -> Void
    
    @State private var inputString: String = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.body.bold())
                    .foregroundStyle(.primary)
                
                Text("\(product.stock) \(product.unit) - \(product.price.formattedRupiah)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if quantity == 0 {
                Button(action: onAdd) {
                    Text("Add")
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
                .disabled(product.stock <= 0)
            } else {
                HStack(spacing: 0) {
                    Button(action: onDecrease) {
                        Image(systemName: "minus")
                            .font(.subheadline.bold())
                            .foregroundStyle(.primary)
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.borderless)
                    
                    Divider()
                        .frame(height: 18)
                    
                    TextField("", text: $inputString)
                        .keyboardType(.numberPad)
                        .focused($isFocused)
                        .font(.body.bold())
                        .frame(width: 36)
                        .multilineTextAlignment(.center)
                        .onChange(of: inputString) { _, newValue in
                            let filtered = newValue.filter { $0.isNumber }
                            if filtered != newValue {
                                inputString = filtered
                            }
                            if let newQty = Int(filtered) {
                                if newQty > 0 {
                                    let clampedQty = min(newQty, product.stock)
                                    if clampedQty != quantity {
                                        onChangeQuantity(clampedQty)
                                    }
                                }
                            }
                        }
                        .onChange(of: isFocused) { _, newValue in
                            if !newValue { // Lost focus
                                if inputString.isEmpty || Int(inputString) == 0 {
                                    onChangeQuantity(1)
                                    inputString = "1"
                                } else {
                                    inputString = String(quantity)
                                }
                            }
                        }
                    
                    Divider()
                        .frame(height: 18)
                    
                    Button(action: onIncrease) {
                        Image(systemName: "plus")
                            .font(.subheadline.bold())
                            .foregroundStyle(quantity >= product.stock ? Color.secondary : .primary)
                            .frame(width: 32, height: 32)
                    }
                    .disabled(quantity >= product.stock)
                    .buttonStyle(.borderless)
                }
                .background(Color(.systemGray6))
                .clipShape(Capsule())
                .onAppear {
                    inputString = String(quantity)
                }
                .onChange(of: quantity) { _, newValue in
                    if !isFocused {
                        inputString = String(newValue)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SalesView()
        .modelContainer(PreviewContainer.container)
}
