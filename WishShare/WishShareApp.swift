//
//  WishShareApp.swift
//  WishShare
//
//  Created by Thea Jenny Kolnes on 14/09/2026.
//

import SwiftUI

@main
struct WishShareApp: App {
    @StateObject private var authController = AuthController()
    @StateObject private var wishListController = WishListController()
    @StateObject private var addFriendsController = AddFriendsController()
    @StateObject private var languageController = LanguageController()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .environmentObject(authController)
        .environmentObject(wishListController)
        .environmentObject(addFriendsController)
        .environmentObject(languageController)
    }
}
