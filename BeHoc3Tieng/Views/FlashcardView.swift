import SwiftUI

enum DeckMode: String, CaseIterable, Identifiable {
    case animal
    case object
    case all
    case favorites

    var id: String { rawValue }

    var label: String {
        switch self {
        case .animal: return "🦁 Động vật"
        case .object: return "✈️ Đồ vật"
        case .all: return "🌈 Cả 200"
        case .favorites: return "⭐ Yêu thích"
        }
    }
}

struct FlashcardView: View {
    @Binding var deckMode: DeckMode
    @Binding var categoryFilter: String

    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var deck: [WordItem] = []
    @State private var currentIndex = 0
    @State private var isShuffled = false
    @State private var autoPlay = false
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Deck selector chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(DeckMode.allCases) { mode in
                                let active = deckMode == mode
                                Button {
                                    speech.stop()
                                    deckMode = mode
                                    categoryFilter = "all"
                                    rebuildDeck()
                                    speech.hapticLight(enabled: store.hapticsEnabled)
                                } label: {
                                    Text(mode.label)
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

                    // Tools row
                    HStack(spacing: 8) {
                        Button {
                            isShuffled.toggle()
                            rebuildDeck()
                            speech.hapticLight(enabled: store.hapticsEnabled)
                        } label: {
                            Text("🔀 Trộn")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(isShuffled ? Color(hex: "#B45309") : AppTheme.inkSoft)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .background(isShuffled ? AppTheme.amberSoft : Color.white)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(isShuffled ? AppTheme.amber : AppTheme.ink.opacity(0.08), lineWidth: 1.5))
                        }
                        .buttonStyle(.plain)

                        Button {
                            autoPlay.toggle()
                            speech.hapticLight(enabled: store.hapticsEnabled)
                        } label: {
                            Text("🔊 Tự đọc")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(autoPlay ? Color(hex: "#B45309") : AppTheme.inkSoft)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .background(autoPlay ? AppTheme.amberSoft : Color.white)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(autoPlay ? AppTheme.amber : AppTheme.ink.opacity(0.08), lineWidth: 1.5))
                        }
                        .buttonStyle(.plain)

                        Spacer()
                        Text(deck.isEmpty ? "0 / 0" : "\(currentIndex + 1) / \(deck.count)")
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.inkSoft)
                    }
                    .padding(.horizontal, 16)

                    // Progress bar
                    GeometryReader { geo in
                        let ratio = deck.isEmpty ? 0 : CGFloat(currentIndex + 1) / CGFloat(deck.count)
                        ZStack(alignment: .leading) {
                            Capsule().fill(AppTheme.ink.opacity(0.08))
                            Capsule()
                                .fill(LinearGradient(colors: [AppTheme.coral, AppTheme.amber], startPoint: .leading, endPoint: .trailing))
                                .frame(width: geo.size.width * ratio)
                        }
                    }
                    .frame(height: 10)
                    .padding(.horizontal, 16)

                    if deck.isEmpty {
                        VStack(spacing: 12) {
                            Text("⭐").font(.system(size: 56))
                            Text("Chưa có thẻ yêu thích")
                                .font(.system(size: 19, weight: .heavy, design: .rounded))
                            Text("Hãy chạm biểu tượng ngôi sao ở bất kỳ từ nào để thêm vào bộ thẻ ôn tập nhé!")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(AppTheme.inkSoft)
                                .multilineTextAlignment(.center)
                        }
                        .padding(40)
                    } else {
                        let safeIndex = min(max(currentIndex, 0), deck.count - 1)
                        let item = deck[safeIndex]

                        FlashcardContentView(item: item, isSheet: false)
                            .frame(maxWidth: 560)
                            .padding(.horizontal, 16)
                            .offset(x: dragOffset)
                            .rotationEffect(.degrees(Double(dragOffset) / 40.0))
                            .gesture(
                                DragGesture(minimumDistance: 24)
                                    .onChanged { value in
                                        dragOffset = value.translation.width * 0.65
                                    }
                                    .onEnded { value in
                                        let threshold: CGFloat = 65
                                        if value.translation.width < -threshold {
                                            step(by: 1)
                                        } else if value.translation.width > threshold {
                                            step(by: -1)
                                        }
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                                            dragOffset = 0
                                        }
                                    }
                            )

                        // Navigation buttons
                        HStack(spacing: 10) {
                            Button {
                                step(by: -1)
                            } label: {
                                Text("← Trước")
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .foregroundColor(AppTheme.ink)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(AppTheme.ink.opacity(0.08), lineWidth: 1.5))
                                    .shadow(color: AppTheme.ink.opacity(0.06), radius: 6, y: 3)
                            }
                            .buttonStyle(.plain)

                            Button {
                                speech.stop()
                                speech.hapticLight(enabled: store.hapticsEnabled)
                                if deck.count > 1 {
                                    var next = currentIndex
                                    while next == currentIndex {
                                        next = Int.random(in: 0..<deck.count)
                                    }
                                    currentIndex = next
                                    maybeAutoPlay()
                                }
                            } label: {
                                Text("🎲")
                                    .font(.system(size: 20))
                                    .frame(width: 56, height: 50)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(AppTheme.ink.opacity(0.08), lineWidth: 1.5))
                                    .shadow(color: AppTheme.ink.opacity(0.06), radius: 6, y: 3)
                            }
                            .buttonStyle(.plain)

                            Button {
                                step(by: 1)
                            } label: {
                                Text("Tiếp →")
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(AppTheme.blue)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .shadow(color: AppTheme.blue.opacity(0.32), radius: 8, y: 4)
                            }
                            .buttonStyle(.plain)
                        }
                        .frame(maxWidth: 560)
                        .padding(.horizontal, 16)

                        Text("👆 Chạm hình để nghe • Vuốt trái/phải để đổi thẻ")
                            .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.inkMuted)
                            .padding(.top, 2)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Thẻ học")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    StarBadge(count: store.stars)
                }
            }
            .onAppear {
                rebuildDeck()
            }
            .onChange(of: deckMode) { _ in rebuildDeck() }
            .onChange(of: categoryFilter) { _ in rebuildDeck() }
        }
    }

    private func rebuildDeck() {
        var list: [WordItem]
        switch deckMode {
        case .animal: list = store.animals
        case .object: list = store.objects
        case .all: list = store.allItems
        case .favorites: list = store.favoriteItems
        }
        if categoryFilter != "all" {
            let filtered = list.filter { $0.category == categoryFilter }
            if !filtered.isEmpty { list = filtered }
        }
        deck = isShuffled ? list.shuffled() : list
        currentIndex = 0
    }

    private func step(by delta: Int) {
        guard !deck.isEmpty else { return }
        speech.stop()
        speech.hapticLight(enabled: store.hapticsEnabled)
        currentIndex = (currentIndex + delta + deck.count) % deck.count
        maybeAutoPlay()
    }

    private func maybeAutoPlay() {
        guard autoPlay, deck.indices.contains(currentIndex) else { return }
        speech.speakAllThree(deck[currentIndex], rate: store.speed.rate)
    }
}
