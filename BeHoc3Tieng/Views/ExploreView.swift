import SwiftUI

struct ExploreView: View {
    let onOpenFlashcards: (String, String) -> Void

    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var selectedGroup = "animal"
    @State private var selectedCategory = "all"
    @State private var searchText = ""
    @State private var activeItem: WordItem?

    private var categories: [WordCategory] {
        selectedGroup == "animal" ? store.animalCategories : store.objectCategories
    }

    private var filteredItems: [WordItem] {
        let base = selectedGroup == "animal" ? store.animals : store.objects
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return base.filter { item in
            if selectedCategory != "all" && item.category != selectedCategory {
                return false
            }
            guard !q.isEmpty else { return true }
            return item.vi.lowercased().contains(q)
                || item.en.lowercased().contains(q)
                || item.ja.lowercased().contains(q)
                || item.jaKana.lowercased().contains(q)
                || item.jaRomaji.lowercased().contains(q)
        }
    }

    private let columns = [
        GridItem(.adaptive(minimum: 156, maximum: 220), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Group Switcher (100 Động vật / 100 Đồ vật)
                    HStack(spacing: 10) {
                        groupButton(
                            id: "animal",
                            emoji: "🦁",
                            title: "Động vật",
                            subtitle: "\(store.learnedAnimalsCount) / \(store.animals.count)",
                            accent: AppTheme.coral,
                            soft: AppTheme.coralSoft
                        )
                        groupButton(
                            id: "object",
                            emoji: "✈️",
                            title: "Đồ vật",
                            subtitle: "\(store.learnedObjectsCount) / \(store.objects.count)",
                            accent: AppTheme.blue,
                            soft: AppTheme.blueSoft
                        )
                    }
                    .padding(.horizontal, 16)

                    // Category Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categories) { cat in
                                let active = selectedCategory == cat.id
                                Button {
                                    selectedCategory = cat.id
                                    speech.hapticLight(enabled: store.hapticsEnabled)
                                } label: {
                                    HStack(spacing: 5) {
                                        Text(cat.emoji)
                                        Text(cat.label)
                                    }
                                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                                    .foregroundColor(active ? .white : AppTheme.inkSoft)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(active ? AppTheme.ink : Color.white)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule().stroke(active ? Color.clear : AppTheme.ink.opacity(0.08), lineWidth: 1.5)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Count & Quick Flashcard action
                    HStack {
                        Text("\(filteredItems.count) mục")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.inkMuted)
                        Spacer()
                        Button {
                            speech.hapticLight(enabled: store.hapticsEnabled)
                            onOpenFlashcards(selectedGroup, selectedCategory)
                        } label: {
                            Text("🃏 Học thẻ nhóm này")
                                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.blue)
                        }
                    }
                    .padding(.horizontal, 18)

                    // Adaptive Grid (2 cols iPhone, 4-5 cols iPad)
                    if filteredItems.isEmpty {
                        VStack(spacing: 10) {
                            Text("🔍").font(.system(size: 52))
                            Text("Không tìm thấy từ nào")
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.ink)
                            Text("Thử tìm bằng tiếng Việt, tiếng Nhật hoặc tiếng Anh nhé!")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(AppTheme.inkSoft)
                                .multilineTextAlignment(.center)
                        }
                        .padding(36)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filteredItems) { item in
                                WordGridCard(item: item, isCompact: false) {
                                    activeItem = item
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Bé Học 3 Tiếng")
            .searchable(text: $searchText, prompt: "Tìm tiếng Việt, 日本語, English...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    StarBadge(count: store.stars)
                }
            }
            .sheet(item: $activeItem) { item in
                WordDetailSheet(item: item)
                    .environmentObject(store)
                    .environmentObject(speech)
            }
        }
    }

    private func groupButton(id: String, emoji: String, title: String, subtitle: String, accent: Color, soft: Color) -> some View {
        let active = selectedGroup == id
        return Button {
            selectedGroup = id
            selectedCategory = "all"
            speech.hapticLight(enabled: store.hapticsEnabled)
        } label: {
            HStack(spacing: 10) {
                Text(emoji)
                    .font(.system(size: 28))
                    .frame(width: 44, height: 44)
                    .background(active ? soft : AppTheme.surfaceMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.ink)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(active ? accent : AppTheme.inkMuted)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(active ? accent : Color.clear, lineWidth: 2)
            )
            .shadow(color: active ? accent.opacity(0.18) : AppTheme.ink.opacity(0.06), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}
