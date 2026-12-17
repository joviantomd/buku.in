//
//  AddEditProductSheet.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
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
    @State private var showingDeleteConfirmation = false
    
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
    
    private func deleteProductAction() {
        guard let product = product else { return }
        modelContext.delete(product)
        try? modelContext.save()
        dismiss()
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    Section(header: Text("Informasi Produk")) {
                        TextField("Nama Produk (misal: Dua Merpati)", text: $name)
                            .font(.body)
                        
                        HStack {
                            Text("Stok Awal")
                                .font(.body)
                            Spacer()
                            TextField("0", value: $stock, format: .number)
                                .font(.body)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                        }
                        
                        HStack {
                            Text("Harga Jual (Rp)")
                                .font(.body)
                            Spacer()
                            TextField("0", value: $price, format: .number)
                                .font(.body)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                        }
                        
                        HStack {
                            Text("Satuan")
                                .font(.body)
                            Spacer()
                            TextField("pcs, baki, sak, dll.", text: $unit)
                                .font(.body)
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
                        .font(.body)
                        .pickerStyle(.navigationLink)
                    }
                }
                
                // Bottom Sticky Buttons Section (HIG-Compliant Native Buttons)
                VStack(spacing: 12) {
                    if product != nil {
                        // Save Changes Button (Primary HIG Large Prominent)
                        Button {
                            save()
                        } label: {
                            Text("Save Changes")
                                .font(.system(.headline, design: .default).bold())
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(!isFormValid)
                        
                        // Delete Product Button (Secondary HIG Large Destructive)
                        Button(role: .destructive) {
                            showingDeleteConfirmation = true
                        } label: {
                            Text("Delete Product")
                                .font(.system(.headline, design: .default).bold())
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                        .controlSize(.large)
                    } else {
                        // Add Product Button (Primary HIG Large Prominent)
                        Button {
                            save()
                        } label: {
                            Text("Add Product")
                                .font(.system(.headline, design: .default).bold())
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(!isFormValid)
                    }
                }
                .padding()
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle(product == nil ? "Add Product" : "Edit Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Delete Product?", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    deleteProductAction()
                }
            } message: {
                Text("Are you sure you want to permanently delete this product?")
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
