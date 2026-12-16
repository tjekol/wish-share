//
//  RootView.swift
//  WishShare
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject private var authController: AuthController
    @EnvironmentObject private var languageController: LanguageController

    var body: some View {
        Group {
            if authController.isLoggedIn {
                ContentView()
            } else {
                LoginView()
            }
        }
        .environment(\.locale, languageController.locale ?? Locale.autoupdatingCurrent)
        .task {
            await authController.restoreSession()
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AuthController())
        .environmentObject(WishListController())
        .environmentObject(AddFriendsController())
        .environmentObject(LanguageController())
}
