//
//  Buku_inApp.swift
//  Buku.in
//
//  Created by Jovianto Dumalang on 17/06/26.
//

import SwiftUI

@main
struct Buku_inApp: App {
    @State private var selection = 0
    
    
    var body: some Scene {
        WindowGroup {
//            ContentView()
            TabView(selection: $selection) {
                Tab("Sales", systemImage: "receipt", value: 0) {
                    SalesView()
                }


                Tab("Summary", systemImage: "chart.bar", value: 1) {
                    SummaryView()
                }


                Tab("Account", systemImage: "shippingbox", value: 2) {
                    ProductsView()
                }
            }
        }
    }
}
