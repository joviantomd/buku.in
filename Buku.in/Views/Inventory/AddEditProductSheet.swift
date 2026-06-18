//
//  AddEditProductSheet.swift
//  Buku.in
//
//  Created by Antigravity on 18/06/26.
//

import SwiftUI
import SwiftData

struct AddEditProductSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var product: Product? // Nil if adding new
    var categories: [Category]
    
    @State private var name = ""
    @State private var stock = 0
    @State private var price = 0
    @State private var unit = "pcs"
    @State private var selectedCategory: Category?
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !unit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        price > 0 &&
        stock >= 0
    }
    
    private func save() {
        guard isFormValid else { return }
        
        if let product = product {
            // Edit mode
            product.name = name
            product.stock = stock
            product.price = price
            product.unit = unit
            product.category = selectedCategory
        } else {
            // Add mode
            let newProduct = Product(
                name: name,
                unit: unit,
                price: price,
                stock: stock,
                createdAt: Date(),
                category: selectedCategory
            )
            modelContext.insert(newProduct)
        }
        
        try? modelContext.save()
        dismiss()
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Informasi Produk")) {
                    TextField("Nama Produk (misal: Dua Merpati)", text: $name)
                    
                    HStack {
                        Text("Stok Awal")
                        Spacer()
                        TextField("0", value: $stock, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Harga Jual (Rp)")
                        Spacer()
                        TextField("0", value: $price, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Satuan")
                        Spacer()
                        TextField("pcs, baki, sak, dll.", text: $unit)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section(header: Text("Kategori")) {
                    Picker("Pilih Kategori", selection: $selectedCategory) {
                        Text("Tidak ada kategori (Other)").tag(nil as Category?)
                        
                        ForEach(categories) { category in
                            Text(category.name).tag(category as Category?)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
            }
            .navigationTitle(product == nil ? "Add Product" : "Edit Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(product == nil ? "Add Product" : "Save Changes") {
                        save()
                    }
                    .disabled(!isFormValid)
                }
            }
            .onAppear {
                if let product = product {
                    name = product.name
                    stock = product.stock
                    price = product.price
                    unit = product.unit
                    selectedCategory = product.category
                } else if let firstCategory = categories.first {
                    selectedCategory = firstCategory
                }
            }
        }
    }
}
