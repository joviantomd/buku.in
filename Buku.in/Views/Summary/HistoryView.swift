//
//  HistoryView.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \Transaction.createdAt, order: .reverse) private var transactions: [Transaction]
    
    @Binding var path: NavigationPath
    
    @State private var timeRange = 2 // Month
    @State private var selectedDate = Date()
    
    // Custom date range state
    @State private var showingCustomDatePicker = false
    @State private var customStartDate = Date()
    @State private var customEndDate = Date()
    
    // Inline date picker state
    @State private var showingInlineDatePicker = false
    
    private let calendar = Calendar.current
    
    private var dateRangeString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        switch timeRange {
        case 0:
            formatter.dateFormat = "d MMMM yyyy"
            return formatter.string(from: selectedDate)
        case 1:
            let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)) ?? selectedDate
            let endOfWeek = calendar.date(byAdding: .day, value: 6, to: startOfWeek) ?? selectedDate
            formatter.dateFormat = "d MMM"
            let startStr = formatter.string(from: startOfWeek)
            formatter.dateFormat = "d MMM yyyy"
            let endStr = formatter.string(from: endOfWeek)
            return "\(startStr) - \(endStr)"
        case 2:
            formatter.dateFormat = "MMMM yyyy"
            return formatter.string(from: selectedDate)
        default:
            formatter.dateFormat = "d MMM yyyy"
            let startStr = formatter.string(from: customStartDate)
            let endStr = formatter.string(from: customEndDate)
            return "\(startStr) - \(endStr)"
        }
    }
    
    private var filteredTransactions: [Transaction] {
        transactions.filter { transaction in
            switch timeRange {
            case 0:
                return calendar.isDate(transaction.createdAt, inSameDayAs: selectedDate)
            case 1:
                let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)) ?? selectedDate
                let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek) ?? selectedDate
                return transaction.createdAt >= startOfWeek && transaction.createdAt < endOfWeek
            case 2:
                let components1 = calendar.dateComponents([.year, .month], from: selectedDate)
                let components2 = calendar.dateComponents([.year, .month], from: transaction.createdAt)
                return components1.year == components2.year && components1.month == components2.month
            default:
                let startOfDay = calendar.startOfDay(for: customStartDate)
                let endOfDay = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: customEndDate) ?? customEndDate
                return transaction.createdAt >= startOfDay && transaction.createdAt <= endOfDay
            }
        }
    }
    
    private func adjustDate(by value: Int) {
        let component: Calendar.Component
        switch timeRange {
        case 0: component = .day
        case 1: component = .weekOfYear
        case 2: component = .month
        default: return
        }
        
        if let newDate = calendar.date(byAdding: component, value: value, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Segmented Picker
            Picker("Range", selection: $timeRange) {
                Text("Day").tag(0)
                Text("Week").tag(1)
                Text("Month").tag(2)
                Text("Custom").tag(3)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            // Date navigation
            HStack {
                if timeRange != 3 {
                    Button {
                        adjustDate(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .padding(8)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(Circle())
                    }
                }
                
                Spacer()
                
                Button {
                    if timeRange == 3 {
                        showingCustomDatePicker = true
                    } else {
                        showingInlineDatePicker = true
                    }
                } label: {
                    Text(dateRangeString)
                        .font(.headline)
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                }
                
                Spacer()
                
                if timeRange != 3 {
                    Button {
                        adjustDate(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .padding(8)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(Circle())
                    }
                }
            }
            .padding(.horizontal)
            
            // Transaction List
            if filteredTransactions.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "receipt")
                        .font(.largeTitle)
                        .imageScale(.large)
                        .foregroundStyle(.secondary)
                    Text("Belum ada transaksi")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(filteredTransactions) { transaction in
                        NavigationLink(value: SummaryRoute.transactionDetail(transaction)) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Transaction #\(transaction.transactionNumber)")
                                        .font(.headline)
                                    
                                    Text(transaction.createdAt, style: .date)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text(transaction.total.formattedRupiah)
                                        .font(.headline)
                                        .foregroundStyle(.blue)
                                    
                                    let itemCount = transaction.items?.reduce(0) { $0 + $1.quantity } ?? 0
                                    Text("\(itemCount) items")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .listRowBackground(Color(.secondarySystemGroupedBackground))
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingCustomDatePicker) {
            CustomDateRangePickerSheet(startDate: $customStartDate, endDate: $customEndDate)
        }
        .sheet(isPresented: $showingInlineDatePicker) {
            InlineDatePickerSheet(selectedDate: $selectedDate, timeRange: timeRange)
        }
        .onChange(of: timeRange) { _, newValue in
            if newValue == 3 {
                showingCustomDatePicker = true
            }
        }
        .onChange(of: customStartDate) { _, newValue in
            if customEndDate < newValue {
                customEndDate = newValue
            }
        }
    }
}
