import SwiftUI

@main
struct BeHoc3TiengApp: App {
    @StateObject private var store = ProgressStore()
    @StateObject private var speech = SpeechService()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
                .environmentObject(speech)
                .preferredColorScheme(.light)
        }
    }
}

enum AppTab: Hashable {
    case explore
    case flashcard
    case quiz
    case settings
}

struct MainTabView: View {
    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var selectedTab: AppTab = .explore
    @State private var flashcardDeck: DeckMode = .animal
    @State private var flashcardCategory: String = "all"

    var body: some View {
        TabView(selection: $selectedTab) {
            ExploreView(onOpenFlashcards: { group, category in
                flashcardDeck = group == "object" ? .object : .animal
                flashcardCategory = category
                selectedTab = .flashcard
            })
            .tabItem {
                Label("Khám phá", systemImage: "square.grid.2x2.fill")
            }
            .tag(AppTab.explore)

            FlashcardView(deckMode: $flashcardDeck, categoryFilter: $flashcardCategory)
                .tabItem {
                    Label("Thẻ học", systemImage: "rectangle.stack.fill")
                }
                .tag(AppTab.flashcard)

            QuizView()
                .tabItem {
                    Label("Trò chơi", systemImage: "gamecontroller.fill")
                }
                .tag(AppTab.quiz)

            SettingsView(onStudyFavorites: {
                flashcardDeck = .favorites
                flashcardCategory = "all"
                selectedTab = .flashcard
            })
            .tabItem {
                Label("Cài đặt", systemImage: "star.fill")
            }
            .tag(AppTab.settings)
        }
        .tint(AppTheme.coral)
        .onChange(of: selectedTab) { _ in
            speech.stop()
        }
    }
}
