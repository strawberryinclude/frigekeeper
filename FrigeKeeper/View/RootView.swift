//
//  RootView.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import SwiftUI


struct RootView: View {
    @EnvironmentObject var authVM: AuthViewModel 
    @StateObject private var inventoryStore = InventoryStore()
    var body: some View {
        Group {
            if authVM.isSignedIn {
                ContentView()
                    .transition(.opacity.combined(with: .scale))
            } else {
                LogInView()
                    .transition(.opacity)
            }
        }
        .environmentObject(inventoryStore) 
        .animation(.snappy, value: authVM.isSignedIn)
    }
}
