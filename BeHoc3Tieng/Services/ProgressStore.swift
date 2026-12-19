import Foundation
import SwiftUI

enum SpeechSpeed: String, CaseIterable, Identifiable {
    case slow
    case normal
    case fast

    var id: String { rawValue }

    var label: String {
        switch self {
        case .slow: return "🐢 Chậm"
        case .normal: return "🙂 Vừa"
        case .fast: return "⚡ Nhanh"
        }
    }

    var rate: Float {
        switch self {
        case .slow: return 0.38
        case .normal: return 0.47
        case .fast: return 0.56
        }
    }
}

@MainActor
final class ProgressStore: ObservableObject {
    @Published private(set) var animalCategories: [WordCategory] = []
    @Published private(set) var objectCategories: [WordCategory] = []
    @Published private(set) var allItems: [WordItem] = []

    @Published var favorites: Set<String> = [] { didSet { persist() } }
    @Published var learned: Set<String> = [] { didSet { persist() } }
    @Published var stars: Int = 0 { didSet { persist() } }
    @Published var bestStreak: Int = 0 { didSet { persist() } }
    @Published var speed: SpeechSpeed = .normal { didSet { persist() } }
    @Published var hapticsEnabled: Bool = true { didSet { persist() } }
    @Published var showRomaji: Bool = true { didSet { persist() } }

    private let defaults = UserDefaults.standard
    private var isBootstrapping = true

    private enum Keys {
        static let favorites = "bh3t_favorites"
        static let learned = "bh3t_learned"
        static let stars = "bh3t_stars"
        static let bestStreak = "bh3t_bestStreak"
        static let speed = "bh3t_speed"
        static let haptics = "bh3t_haptics"
        static let showRomaji = "bh3t_showRomaji"
    }

    init() {
        loadCatalog()
        loadUserDefaults()
        isBootstrapping = false
    }

    var animals: [WordItem] {
        allItems.filter { $0.group == "animal" }
    }

    var objects: [WordItem] {
        allItems.filter { $0.group == "object" }
    }

    var favoriteItems: [WordItem] {
        allItems.filter { favorites.contains($0.id) }
    }

    var learnedAnimalsCount: Int {
        animals.filter { learned.contains($0.id) }.count
    }

    var learnedObjectsCount: Int {
        objects.filter { learned.contains($0.id) }.count
    }

    func categoryLabel(for id: String) -> String {
        if let cat = (animalCategories + objectCategories).first(where: { $0.id == id }) {
            return "\(cat.emoji) \(cat.label)"
        }
        return ""
    }

    func isFavorite(_ id: String) -> Bool {
        favorites.contains(id)
    }

    func isLearned(_ id: String) -> Bool {
        learned.contains(id)
    }

    func toggleFavorite(_ id: String) -> Bool {
        if favorites.contains(id) {
            favorites.remove(id)
            return false
        } else {
            favorites.insert(id)
            return true
        }
    }

    func toggleLearned(_ id: String) -> Bool {
        if learned.contains(id) {
            learned.remove(id)
            return false
        } else {
            learned.insert(id)
            stars += 1
            return true
        }
    }

    func addStars(_ amount: Int) {
        guard amount > 0 else { return }
        stars += amount
    }

    func recordStreak(_ streak: Int) {
        if streak > bestStreak {
            bestStreak = streak
        }
    }

    func resetAll() {
        favorites = []
        learned = []
        stars = 0
        bestStreak = 0
    }

    private func loadCatalog() {
        guard let url = Bundle.main.url(forResource: "words", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? JSONDecoder().decode(WordCatalog.self, from: data) else {
            return
        }
        animalCategories = catalog.animalCategories
        objectCategories = catalog.objectCategories
        allItems = catalog.items
    }

    private func loadUserDefaults() {
        if let favArray = defaults.array(forKey: Keys.favorites) as? [String] {
            favorites = Set(favArray)
        }
        if let learnArray = defaults.array(forKey: Keys.learned) as? [String] {
            learned = Set(learnArray)
        }
        stars = defaults.integer(forKey: Keys.stars)
        bestStreak = defaults.integer(forKey: Keys.bestStreak)
        if let rawSpeed = defaults.string(forKey: Keys.speed),
           let parsed = SpeechSpeed(rawValue: rawSpeed) {
            speed = parsed
        }
        if defaults.object(forKey: Keys.haptics) != nil {
            hapticsEnabled = defaults.bool(forKey: Keys.haptics)
        }
        if defaults.object(forKey: Keys.showRomaji) != nil {
            showRomaji = defaults.bool(forKey: Keys.showRomaji)
        }
    }

    private func persist() {
        guard !isBootstrapping else { return }
        defaults.set(Array(favorites), forKey: Keys.favorites)
        defaults.set(Array(learned), forKey: Keys.learned)
        defaults.set(stars, forKey: Keys.stars)
        defaults.set(bestStreak, forKey: Keys.bestStreak)
        defaults.set(speed.rawValue, forKey: Keys.speed)
        defaults.set(hapticsEnabled, forKey: Keys.haptics)
        defaults.set(showRomaji, forKey: Keys.showRomaji)
    }
}
