//
//  SalesView.swift
//  Buku.in
//
//  Created by Antigravity on 18/06/26.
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
    
    private var filteredProducts: [Product] {
        products.filter { product in
            let matchesCategory = selectedCategory == nil || product.category?.id == selectedCategory?.id
            let matchesSearch = searchText.isEmpty || product.name.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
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
                    // Title Bar (following HIG Dynamic Type)
                    Text("Summary")
                        .font(.largeTitle.bold())
                        .padding(.horizontal)
                        .padding(.top, 10)
                    
                    // Search Bar
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        
                        TextField("Search", text: $searchText)
                            .font(.body)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(12)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                    
                    // Category Chips
                    if !categories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                // "All" chip
                                Button {
                                    selectedCategory = nil
                                } label: {
                                    Text("Semua")
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(selectedCategory == nil ? Color.blue : Color(.secondarySystemGroupedBackground))
                                        .foregroundStyle(selectedCategory == nil ? .white : .primary)
                                        .clipShape(Capsule())
                                }
                                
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
                                            }
                                        )
                                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                                    }
                                }
                            }
                            
                            // Section 2: Catalog list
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
                                        }
                                    )
                                    .listRowBackground(Color(.secondarySystemGroupedBackground))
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
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(product.stock > 0 ? Color.blue : Color.gray)
                        .clipShape(Capsule())
                }
                .disabled(product.stock <= 0)
                .buttonStyle(.borderless)
            } else {
                HStack(spacing: 12) {
                    Button(action: onDecrease) {
                        Image(systemName: "minus")
                            .font(.subheadline.bold())
                            .foregroundStyle(.primary)
                            .frame(width: 28, height: 28)
                            .background(Color(.systemGray5))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.borderless)
                    
                    Text("\(quantity)")
                        .font(.body)
                        .fontWeight(.semibold)
                        .frame(minWidth: 20)
                    
                    Button(action: onIncrease) {
                        Image(systemName: "plus")
                            .font(.subheadline.bold())
                            .foregroundStyle(.primary)
                            .frame(width: 28, height: 28)
                            .background(Color(.systemGray5))
                            .clipShape(Circle())
                    }
                    .disabled(quantity >= product.stock)
                    .buttonStyle(.borderless)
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
