//
//  SummaryView.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI
import SwiftData
import Charts

enum SummaryRoute: Hashable {
    case history
    case transactionDetail(Transaction)
}

struct SummaryView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Transaction.createdAt, order: .reverse) private var transactions: [Transaction]
    @Query private var products: [Product]
    
    @State private var timeRange = 2 // 0: Day, 1: Week, 2: Month, 3: Custom
    @State private var selectedDate = Date()
    @State private var path = NavigationPath()
    
    // Custom date range state
    @State private var showingCustomDatePicker = false
    @State private var customStartDate = Date()
    @State private var customEndDate = Date()
    
    // Inline date picker state
    @State private var showingInlineDatePicker = false
    
    private let calendar = Calendar.current
    
    // Date range helper for the selected period
    private var dateRangeString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        
        switch timeRange {
        case 0: // Day
            formatter.dateFormat = "d MMMM yyyy"
            return formatter.string(from: selectedDate)
        case 1: // Week
            let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)) ?? selectedDate
            let endOfWeek = calendar.date(byAdding: .day, value: 6, to: startOfWeek) ?? selectedDate
            formatter.dateFormat = "d MMM"
            let startStr = formatter.string(from: startOfWeek)
            formatter.dateFormat = "d MMM yyyy"
            let endStr = formatter.string(from: endOfWeek)
            return "\(startStr) - \(endStr)"
        case 2: // Month
            formatter.dateFormat = "MMMM yyyy"
            return formatter.string(from: selectedDate)
        default: // Custom
            formatter.dateFormat = "d MMM yyyy"
            let startStr = formatter.string(from: customStartDate)
            let endStr = formatter.string(from: customEndDate)
            return "\(startStr) - \(endStr)"
        }
    }
    
    // Filter transactions based on selected date range
    private var filteredTransactions: [Transaction] {
        transactions.filter { transaction in
            switch timeRange {
            case 0: // Day
                return calendar.isDate(transaction.createdAt, inSameDayAs: selectedDate)
            case 1: // Week
                let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)) ?? selectedDate
                let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek) ?? selectedDate
                return transaction.createdAt >= startOfWeek && transaction.createdAt < endOfWeek
            case 2: // Month
                let components1 = calendar.dateComponents([.year, .month], from: selectedDate)
                let components2 = calendar.dateComponents([.year, .month], from: transaction.createdAt)
                return components1.year == components2.year && components1.month == components2.month
            default: // Custom
                let startOfDay = calendar.startOfDay(for: customStartDate)
                let endOfDay = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: customEndDate) ?? customEndDate
                return transaction.createdAt >= startOfDay && transaction.createdAt <= endOfDay
            }
        }
    }
    
    // Calculate total revenue
    private var totalRevenue: Int {
        filteredTransactions.reduce(0) { $0 + $1.total }
    }
    
    // Calculate top products sold in this period
    private var topProducts: [(name: String, count: Int, unit: String)] {
        var counts: [String: (count: Int, unit: String)] = [:]
        
        for transaction in filteredTransactions {
            guard let items = transaction.items else { continue }
            for item in items {
                let name = item.productName
                let unit = item.productUnit
                if let current = counts[name] {
                    counts[name] = (current.count + item.quantity, unit)
                } else {
                    counts[name] = (item.quantity, unit)
                }
            }
        }
        
        return counts.map { (name: $0.key, count: $0.value.count, unit: $0.value.unit) }
            .sorted { $0.count > $1.count }
    }
    
    // Aggregated chart trend data to prevent overlapping/stacked bars
    private var aggregatedChartData: [DailyRevenue] {
        let grouped: [Date: Int]
        if timeRange == 0 {
            // Day mode: group by hour
            grouped = Dictionary(grouping: filteredTransactions) { transaction in
                let components = calendar.dateComponents([.year, .month, .day, .hour], from: transaction.createdAt)
                return calendar.date(from: components) ?? transaction.createdAt
            }.mapValues { txs in
                txs.reduce(0) { $0 + $1.total }
            }
        } else {
            // Week, Month, Custom modes: group by day
            grouped = Dictionary(grouping: filteredTransactions) { transaction in
                calendar.startOfDay(for: transaction.createdAt)
            }.mapValues { txs in
                txs.reduce(0) { $0 + $1.total }
            }
        }
        
        return grouped.map { DailyRevenue(date: $0.key, total: $0.value) }
            .sorted { $0.date < $1.date }
    }
    
    // Helper to adjust the date forward/backward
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
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 20) {
                    // Time Range Selector
                    Picker("Time Range", selection: $timeRange) {
                        Text("Day").tag(0)
                        Text("Week").tag(1)
                        Text("Month").tag(2)
                        Text("Custom").tag(3)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    
                    // Date Navigation / Custom Range Display Button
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
                    
                    // Metric Summary Cards
                    HStack(spacing: 16) {
                        // Revenue Card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Revenue")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fontWeight(.semibold)
                            
                            Text(totalRevenue.formattedRupiah)
                                .font(.title3.bold())
                                .minimumScaleFactor(0.8)
                                .lineLimit(1)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        // Transaction Count Card
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Transactions")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fontWeight(.semibold)
                            
                            Text("\(filteredTransactions.count)")
                                .font(.title2.bold())
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                    
                    // Top Products Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Top Products")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if topProducts.isEmpty {
                            Text("Tidak ada transaksi pada periode ini")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 20)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(topProducts.prefix(3).enumerated()), id: \.offset) { index, item in
                                    HStack {
                                        Text("\(index + 1)")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundStyle(.secondary)
                                            .frame(width: 20, alignment: .leading)
                                        
                                        Text(item.name)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        
                                        Spacer()
                                        
                                        Text("\(item.count) \(item.unit)")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundStyle(.blue)
                                    }
                                    .padding(.vertical, 12)
                                    
                                    if index < min(topProducts.count, 3) - 1 {
                                        Divider()
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.horizontal)
                        }
                    }
                    
                    // Chart Section (Daily Revenue Trend)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Sales Trend")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if filteredTransactions.isEmpty {
                            Text("Tidak ada data visualisasi")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 40)
                        } else {
                            Chart {
                                ForEach(aggregatedChartData) { item in
                                    BarMark(
                                        x: .value("Date", item.date, unit: timeRange == 0 ? .hour : .day),
                                        y: .value("Revenue", item.total)
                                    )
                                    .foregroundStyle(Color.blue.gradient)
                                    .cornerRadius(4)
                                }
                            }
                            .frame(height: 180)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Summary")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        path.append(SummaryRoute.history)
                    } label: {
                        Image(systemName: "clock")
                    }
                }
            }
            .navigationDestination(for: SummaryRoute.self) { route in
                switch route {
                case .history:
                    HistoryView(path: $path)
                case .transactionDetail(let transaction):
                    TransactionDetailView(transaction: transaction)
                }
            }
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
}

struct DailyRevenue: Identifiable {
    var id: Date { date }
    let date: Date
    let total: Int
}

#Preview {
    SummaryView()
        .modelContainer(PreviewContainer.container)
}
