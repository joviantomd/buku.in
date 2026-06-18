//
//  AddEditCategorySheet.swift
//  Buku.in
//
//  Created by Antigravity on 18/06/26.
//

import SwiftUI
import SwiftData

struct AddEditCategorySheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var category: Category? // Nil if adding new
    
    @State private var name = ""
    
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
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Nama Kategori")) {
                    TextField("Kategori (misal: Beras, Telur)", text: $name)
                }
            }
            .navigationTitle(category == nil ? "Add Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(category == nil ? "Add Category" : "Save Changes") {
                        save()
                    }
                    .disabled(!isFormValid)
                }
            }
            .onAppear {
                if let category = category {
                    name = category.name
                }
            }
        }
    }
}
