//
//  ProductsView.swift
//  Buku.in
//
//  Created by Antigravity on 18/06/26.
//

import SwiftUI
import SwiftData

struct ProductsView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Product.name) private var products: [Product]
    @Query(sort: \Category.name) private var categories: [Category]
    
    @State private var selectedTab = 0 // 0 for Products, 1 for Categories
    @State private var productSearchText = ""
    @State private var selectedCategoryFilter: Category?
    
    // Sheets/Modals state
    @State private var showingAddProduct = false
    @State private var editingProduct: Product?
    @State private var showingAddCategory = false
    @State private var editingCategory: Category?
    @State private var categoryToDelete: Category?
    @State private var showingDeleteCategoryConfirmation = false
    
    private var filteredProducts: [Product] {
        products.filter { product in
            let matchesCategory = selectedCategoryFilter == nil || product.category?.id == selectedCategoryFilter?.id
            let matchesSearch = productSearchText.isEmpty || product.name.localizedCaseInsensitiveContains(productSearchText)
            return matchesCategory && matchesSearch
        }
    }
    
    private func deleteProduct(at offsets: IndexSet) {
        for index in offsets {
            let product = filteredProducts[index]
            modelContext.delete(product)
        }
        try? modelContext.save()
    }
    
    private func confirmDeleteCategory(_ category: Category) {
        categoryToDelete = category
        showingDeleteCategoryConfirmation = true
    }
    
    private func deleteCategoryAction() {
        guard let category = categoryToDelete else { return }
        
        // Relasi Category -> Product.category sudah diset dengan .nullify, jadi aman
        modelContext.delete(category)
        try? modelContext.save()
        
        categoryToDelete = nil
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Segmented Picker
                Picker("Inventory Segment", selection: $selectedTab) {
                    Text("Products").tag(0)
                    Text("Categories").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                if selectedTab == 0 {
                    // PRODUCTS TAB
                    productsTab
                } else {
                    // CATEGORIES TAB
                    categoriesTab
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Inventory")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if selectedTab == 0 {
                            showingAddProduct = true
                        } else {
                            showingAddCategory = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            // Add Product Sheet
            .sheet(isPresented: $showingAddProduct) {
                AddEditProductSheet(categories: categories)
            }
            // Edit Product Sheet
            .sheet(item: $editingProduct) { product in
                AddEditProductSheet(product: product, categories: categories)
            }
            // Add Category Sheet
            .sheet(isPresented: $showingAddCategory) {
                AddEditCategorySheet()
            }
            // Edit Category Sheet
            .sheet(item: $editingCategory) { category in
                AddEditCategorySheet(category: category)
            }
            // Delete Category Confirmation Dialog
            .confirmationDialog(
                "Delete Category?\nProducts in this category will no longer be grouped under it.",
                isPresented: $showingDeleteCategoryConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    deleteCategoryAction()
                }
                Button("Cancel", role: .cancel) {
                    categoryToDelete = nil
                }
            }
        }
    }
    
    // MARK: - Products Tab View
    private var productsTab: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                
                TextField("Search", text: $productSearchText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                
                if !productSearchText.isEmpty {
                    Button {
                        productSearchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
            
            // Category Filter pills
            if !categories.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button {
                            selectedCategoryFilter = nil
                        } label: {
                            Text("Semua")
                                .font(.footnote.weight(.medium))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(selectedCategoryFilter == nil ? Color.blue : Color(.secondarySystemGroupedBackground))
                                .foregroundStyle(selectedCategoryFilter == nil ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        
                        ForEach(categories) { category in
                            Button {
                                selectedCategoryFilter = category
                            } label: {
                                Text(category.name)
                                    .font(.footnote.weight(.medium))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(selectedCategoryFilter?.id == category.id ? Color.blue : Color(.secondarySystemGroupedBackground))
                                    .foregroundStyle(selectedCategoryFilter?.id == category.id ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            
            // Product List
            if filteredProducts.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "shippingbox.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("Belum ada produk")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(filteredProducts) { product in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(product.name)
                                    .font(.headline)
                                Text("\(product.stock) \(product.unit) - \(product.price.formattedRupiah)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Button {
                                editingProduct = product
                            } label: {
                                Text("Edit")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.blue)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.borderless)
                        }
                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                    }
                    .onDelete(perform: deleteProduct)
                }
                .listStyle(.insetGrouped)
            }
        }
    }
    
    // MARK: - Categories Tab View
    private var categoriesTab: some View {
        Group {
            if categories.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "folder.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("Belum ada kategori")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(categories) { category in
                        HStack {
                            Text(category.name)
                                .font(.headline)
                            
                            Spacer()
                            
                            HStack(spacing: 16) {
                                Button {
                                    editingCategory = category
                                } label: {
                                    Text("Edit")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.blue)
                                }
                                .buttonStyle(.borderless)
                                
                                Button(role: .destructive) {
                                    confirmDeleteCategory(category)
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.subheadline)
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
    }
}

#Preview {
    ProductsView()
        .modelContainer(PreviewContainer.container)
}
