//
//  MainTabView.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 18/06/26.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @State private var selection = 0
    
    var body: some View {
        TabView(selection: $selection) {
            Tab("Sales", systemImage: "receipt", value: 0) {
                SalesView()
            }

            Tab("Summary", systemImage: "chart.bar", value: 1) {
                SummaryView()
            }

            Tab("Inventory", systemImage: "shippingbox", value: 2) {
                ProductsView()
            }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(PreviewContainer.container)
}
