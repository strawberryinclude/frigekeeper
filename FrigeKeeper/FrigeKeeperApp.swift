//
//  FrigeKeeperApp.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import SwiftUI

@main
struct FrigeKeeperApp: App {
//    private let authVM = AuthViewModel(service: MockAuthService())
    @StateObject private var authVM = AuthViewModel(service: MockAuthService())
//    @StateObject private var inventoryStore = InventoryStore()  
//    @StateObject private var store = InventoryStore()
    var body: some Scene {
        WindowGroup {
//            LogInView()
//            ContentView()
//                .environmentObject(store)
            RootView()
                .environmentObject(authVM)
//                .environmentObject(inventoryStore)
        }
    }
}
