//
//  SummaryDatePickerSheets.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI

// MARK: - Custom Date Range Picker Sheet
struct CustomDateRangePickerSheet: View {
    @Binding var startDate: Date
    @Binding var endDate: Date
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Mulai", selection: $startDate, displayedComponents: .date)
                DatePicker("Sampai", selection: $endDate, in: startDate..., displayedComponents: .date)
            }
            .navigationTitle("Pilih Rentang Tanggal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Selesai") {
                        dismiss()
                    }
                }
            }
            .presentationDetents([.fraction(0.4)])
        }
    }
}

// MARK: - Inline Date Picker Sheet
struct InlineDatePickerSheet: View {
    @Binding var selectedDate: Date
    let timeRange: Int
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if timeRange == 2 { // Month mode
                    DatePicker("Pilih Bulan", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .padding(.top, 16)
                    Spacer()
                } else { // Day mode
                    DatePicker("Pilih Tanggal", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    Spacer()
                }
            }
            .navigationTitle(timeRange == 2 ? "Pilih Bulan" : "Pilih Tanggal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Selesai") {
                        dismiss()
                    }
                }
            }
            .presentationDetents([timeRange == 2 ? .fraction(0.45) : .medium])
        }
    }
}
