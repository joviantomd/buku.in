//
//  AddEditCategorySheet.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI
import SwiftData

struct AddEditCategorySheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var category: Category? // Nil if adding new
    
    @State private var name = ""
    @State private var showingDeleteConfirmation = false
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func save() {
        guard isFormValid else { return }
        
        if let category = category {
            category.name = name
        } else {
            let newCategory = Category(name: name)
            modelContext.insert(newCategory)
        }
        
        try? modelContext.save()
        dismiss()
    }
    
    private func deleteCategoryAction() {
        guard let category = category else { return }
        modelContext.delete(category)
        try? modelContext.save()
        dismiss()
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Form {
                    Section(header: Text("Nama Kategori")) {
                        TextField("Kategori (misal: Beras, Telur)", text: $name)
                            .font(.body)
                    }
                }
                
                // Bottom Sticky Buttons Section (HIG-Compliant Native Buttons)
                VStack(spacing: 12) {
                    if category != nil {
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
                        
                        // Delete Category Button (Secondary HIG Large Destructive)
                        Button(role: .destructive) {
                            showingDeleteConfirmation = true
                        } label: {
                            Text("Delete Category")
                                .font(.system(.headline, design: .default).bold())
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                        .controlSize(.large)
                    } else {
                        // Add Category Button (Primary HIG Large Prominent)
                        Button {
                            save()
                        } label: {
                            Text("Add Category")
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
            .navigationTitle(category == nil ? "Add Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Delete Category?", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    deleteCategoryAction()
                }
            } message: {
                Text("Products in this category will no longer be grouped under it.")
            }
            .onAppear {
                if let category = category {
                    name = category.name
                }
            }
        }
    }
}
