//
//  LanguageController.swift
//  WishShare
//

import Combine
import Foundation
import SwiftUI

/// In-app language choice. Defaults to whatever the phone is set to, so the
/// picker only matters for people who want the app in a different language.
@MainActor
final class LanguageController: ObservableObject {
    enum Language: String, CaseIterable, Identifiable {
        case system
        case norwegian = "nb"
        case english = "en"

        var id: String { rawValue }

        var title: LocalizedStringKey {
            switch self {
            case .system: "Systemspråk"
            case .norwegian: "Norsk"
            case .english: "Engelsk"
            }
        }

        var locale: Locale? {
            self == .system ? nil : Locale(identifier: rawValue)
        }
    }

    @AppStorage("appLanguage") private var storedLanguage: String = Language.system.rawValue

    var language: Language {
        get { Language(rawValue: storedLanguage) ?? .system }
        set {
            objectWillChange.send()
            storedLanguage = newValue.rawValue
        }
    }

    /// Nil means "follow the system", which leaves SwiftUI's own locale alone.
    var locale: Locale? {
        language.locale
    }
}
