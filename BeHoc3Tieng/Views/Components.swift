import SwiftUI

// MARK: - Subtle Category Backdrop Decoration
struct CategoryDecoration: View {
    let category: String

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if category == "ocean" {
                    Circle().fill(Color.white.opacity(0.45)).frame(width: 14, height: 14)
                        .position(x: geo.size.width * 0.18, y: geo.size.height * 0.24)
                    Circle().fill(Color.white.opacity(0.45)).frame(width: 20, height: 20)
                        .position(x: geo.size.width * 0.84, y: geo.size.height * 0.28)
                    Circle().fill(Color.white.opacity(0.35)).frame(width: 10, height: 10)
                        .position(x: geo.size.width * 0.76, y: geo.size.height * 0.45)
                } else if category == "bird" || category == "vehicle" {
                    Capsule().fill(Color.white.opacity(0.55)).frame(width: 44, height: 18)
                        .position(x: geo.size.width * 0.22, y: geo.size.height * 0.24)
                    Capsule().fill(Color.white.opacity(0.5)).frame(width: 52, height: 20)
                        .position(x: geo.size.width * 0.80, y: geo.size.height * 0.30)
                } else {
                    Circle().fill(Color.white.opacity(0.42)).frame(width: 26, height: 26)
                        .position(x: geo.size.width * 0.16, y: geo.size.height * 0.22)
                    Circle().fill(Color.white.opacity(0.36)).frame(width: 32, height: 32)
                        .position(x: geo.size.width * 0.86, y: geo.size.height * 0.24)
                    Circle().fill(Color.white.opacity(0.30)).frame(width: 16, height: 16)
                        .position(x: geo.size.width * 0.82, y: geo.size.height * 0.78)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Star Pill Badge
struct StarBadge: View {
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Text("⭐")
                .font(.subheadline)
            Text("\(count)")
                .font(.system(.subheadline, design: .rounded).weight(.heavy))
                .foregroundColor(Color(hex: "#B45309"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.white)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(AppTheme.amber.opacity(0.35), lineWidth: 1))
        .shadow(color: AppTheme.amber.opacity(0.16), radius: 4, y: 2)
    }
}

// MARK: - Illustrated Grid Word Card
struct WordGridCard: View {
    let item: WordItem
    let isCompact: Bool
    let onTap: () -> Void

    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @State private var bounce = false

    private func triggerBounce() {
        bounce = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            bounce = false
        }
    }

    var body: some View {
        let fav = store.isFavorite(item.id)
        let learned = store.isLearned(item.id)

        VStack(alignment: .leading, spacing: 0) {
            // Illustrated Stage
            ZStack {
                item.backgroundColor
                RadialGradient(
                    colors: [Color.white.opacity(0.65), Color.clear],
                    center: UnitPoint(x: 0.5, y: 0.35),
                    startRadius: 4,
                    endRadius: isCompact ? 60 : 85
                )
                CategoryDecoration(category: item.category)

                Ellipse()
                    .fill(AppTheme.ink.opacity(0.12))
                    .frame(width: isCompact ? 42 : 56, height: isCompact ? 9 : 12)
                    .blur(radius: 2)
                    .offset(y: isCompact ? 26 : 34)

                Text(item.emoji)
                    .font(.system(size: isCompact ? 46 : 62))
                    .shadow(color: AppTheme.ink.opacity(0.14), radius: 6, y: 5)
                    .scaleEffect(bounce ? 1.18 : 1.0)
                    .animation(.spring(response: 0.32, dampingFraction: 0.45), value: bounce)

                // Top badges
                VStack {
                    HStack {
                        if learned {
                            Text("✓")
                                .font(.system(size: 12, weight: .black))
                                .foregroundColor(.white)
                                .frame(width: 22, height: 22)
                                .background(AppTheme.mint)
                                .clipShape(Circle())
                                .shadow(color: AppTheme.mint.opacity(0.35), radius: 4, y: 2)
                        }
                        Spacer()
                        Button {
                            _ = store.toggleFavorite(item.id)
                            speech.hapticLight(enabled: store.hapticsEnabled)
                        } label: {
                            Text(fav ? "⭐" : "☆")
                                .font(.system(size: 14))
                                .frame(width: 30, height: 30)
                                .background(Color.white.opacity(0.88))
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.08), radius: 3, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }
                .padding(8)
            }
            .frame(height: isCompact ? 86 : 114)
            .clipped()

            // Text & quick speech buttons
            VStack(alignment: .leading, spacing: 3) {
                Text(item.vi)
                    .font(.system(size: isCompact ? 14 : 15.5, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.ink)
                    .lineLimit(1)

                Text(item.jaKana.isEmpty ? item.ja : item.jaKana)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.pinkDark)
                    .lineLimit(1)

                Text(item.en)
                    .font(.system(size: 11.5, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.blueDark)
                    .lineLimit(1)

                if !isCompact {
                    HStack(spacing: 5) {
                        ForEach(SpokenLanguage.allCases) { lang in
                            let isSpeaking = speech.speakingItemId == item.id && speech.speakingLang == lang
                            Button {
                                triggerBounce()
                                speech.hapticLight(enabled: store.hapticsEnabled)
                                speech.speakItem(item, lang: lang, rate: store.speed.rate)
                            } label: {
                                Text(lang.flag)
                                    .font(.system(size: 13))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 5)
                                    .background(lang.softColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(isSpeaking ? lang.accentColor : Color.clear, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 5)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
        }
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(learned ? AppTheme.mint.opacity(0.45) : AppTheme.ink.opacity(0.08), lineWidth: 1.5)
        )
        .shadow(color: AppTheme.ink.opacity(0.07), radius: 8, y: 4)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onTapGesture {
            speech.hapticLight(enabled: store.hapticsEnabled)
            onTap()
        }
    }
}

// MARK: - Full Interactive Flashcard Body (shared by Flashcard tab & Detail Sheet)
struct FlashcardContentView: View {
    let item: WordItem
    let isSheet: Bool

    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @State private var bounce = false
    @State private var floatUp = false

    private func triggerBounce() {
        bounce = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            bounce = false
        }
    }

    var body: some View {
        let fav = store.isFavorite(item.id)
        let learned = store.isLearned(item.id)

        VStack(spacing: 0) {
            // Giant Illustrated Stage
            ZStack {
                item.backgroundColor
                RadialGradient(
                    colors: [Color.white.opacity(0.75), Color.clear],
                    center: UnitPoint(x: 0.5, y: 0.30),
                    startRadius: 8,
                    endRadius: 150
                )
                CategoryDecoration(category: item.category)

                Ellipse()
                    .fill(AppTheme.ink.opacity(0.14))
                    .frame(width: 112, height: 18)
                    .blur(radius: 4)
                    .offset(y: 64)

                Text(item.emoji)
                    .font(.system(size: isSheet ? 114 : 122))
                    .shadow(color: AppTheme.ink.opacity(0.16), radius: 14, y: 10)
                    .offset(y: floatUp ? -6 : 0)
                    .scaleEffect(bounce ? 1.16 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.45), value: bounce)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                            floatUp = true
                        }
                    }

                // Top badges
                VStack {
                    HStack {
                        Text(store.categoryLabel(for: item.category))
                            .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.inkSoft)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.88))
                            .clipShape(Capsule())
                            .shadow(color: .black.opacity(0.06), radius: 4, y: 2)

                        Spacer()

                        HStack(spacing: 8) {
                            Button {
                                let nowLearned = store.toggleLearned(item.id)
                                if nowLearned {
                                    speech.hapticSuccess(enabled: store.hapticsEnabled)
                                } else {
                                    speech.hapticLight(enabled: store.hapticsEnabled)
                                }
                            } label: {
                                Text(learned ? "✓" : "○")
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundColor(learned ? .white : AppTheme.inkSoft)
                                    .frame(width: 38, height: 38)
                                    .background(learned ? AppTheme.mint : Color.white.opacity(0.9))
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                            }
                            .buttonStyle(.plain)

                            Button {
                                _ = store.toggleFavorite(item.id)
                                speech.hapticLight(enabled: store.hapticsEnabled)
                            } label: {
                                Text(fav ? "⭐" : "☆")
                                    .font(.system(size: 17))
                                    .frame(width: 38, height: 38)
                                    .background(Color.white.opacity(0.9))
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Spacer()
                    if !item.sound.isEmpty {
                        HStack {
                            Spacer()
                            Text("💬 \(item.sound)")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.inkSoft)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(0.88))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(14)
            }
            .frame(height: isSheet ? 220 : 230)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture {
                triggerBounce()
                speech.hapticLight(enabled: store.hapticsEnabled)
                speech.speakItem(item, lang: .vi, rate: store.speed.rate)
            }

            // 3-Language Buttons
            VStack(spacing: 10) {
                languageRow(lang: .vi, word: item.vi, sub: "Tiếng Việt · Chạm để nghe")
                languageRow(
                    lang: .ja,
                    word: item.jaDisplay,
                    sub: (store.showRomaji && !item.jaRomaji.isEmpty)
                        ? "\(item.jaRomaji) · Chạm để nghe tiếng Nhật"
                        : "Chạm để nghe tiếng Nhật"
                )
                languageRow(lang: .en, word: item.en, sub: "English · Chạm để nghe")

                // Speak all 3
                Button {
                    triggerBounce()
                    speech.hapticLight(enabled: store.hapticsEnabled)
                    speech.speakAllThree(item, rate: store.speed.rate)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.3.fill")
                        Text("Đọc cả 3 ngôn ngữ (Việt → Nhật → Anh)")
                    }
                    .font(.system(size: 15.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [AppTheme.coral, Color(hex: "#FF8E53")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: AppTheme.coral.opacity(0.32), radius: 8, y: 4)
                }
                .buttonStyle(.plain)

                if !item.hint.isEmpty {
                    HStack(alignment: .top, spacing: 8) {
                        Text("💡")
                        Text(item.hint)
                            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: "#78350F"))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .background(AppTheme.amberSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(16)
        }
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: isSheet ? 0 : 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: isSheet ? 0 : 28, style: .continuous)
                .stroke(isSheet ? Color.clear : AppTheme.ink.opacity(0.08), lineWidth: 1.5)
        )
        .shadow(color: isSheet ? .clear : AppTheme.ink.opacity(0.08), radius: 14, y: 6)
    }

    private func languageRow(lang: SpokenLanguage, word: String, sub: String) -> some View {
        let isSpeaking = speech.speakingItemId == item.id && speech.speakingLang == lang
        return Button {
            triggerBounce()
            speech.hapticLight(enabled: store.hapticsEnabled)
            speech.speakItem(item, lang: lang, rate: store.speed.rate)
        } label: {
            HStack(spacing: 12) {
                Text(lang.flag)
                    .font(.system(size: 28))
                VStack(alignment: .leading, spacing: 2) {
                    Text(word)
                        .font(.system(size: 21, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.ink)
                        .multilineTextAlignment(.leading)
                    Text(sub)
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.inkSoft)
                }
                Spacer(minLength: 6)
                Image(systemName: isSpeaking ? "waveform" : "speaker.wave.2.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(lang.accentColor)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.92))
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                    .scaleEffect(isSpeaking ? 1.12 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: isSpeaking)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(lang.softColor)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSpeaking ? lang.accentColor : Color.clear, lineWidth: 2.5)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Word Detail Sheet
struct WordDetailSheet: View {
    let item: WordItem
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    var body: some View {
        NavigationStack {
            ScrollView {
                FlashcardContentView(item: item, isSheet: true)
            }
            .background(AppTheme.surface)
            .navigationTitle(item.vi)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") {
                        speech.stop()
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded).weight(.bold))
                }
            }
        }
        .onAppear {
            speech.speakItem(item, lang: .vi, rate: store.speed.rate)
        }
        .onDisappear {
            speech.stop()
        }
    }
}

// MARK: - Simple Confetti Burst Overlay
struct ConfettiView: View {
    @State private var animate = false

    private let colors: [Color] = [
        AppTheme.coral, AppTheme.blue, AppTheme.mint,
        AppTheme.amber, AppTheme.pink, Color.purple
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<32, id: \.self) { i in
                    let x = CGFloat((i * 73) % 100) / 100.0 * geo.size.width
                    let delay = Double(i % 8) * 0.05
                    let dur = 1.2 + Double(i % 5) * 0.22
                    RoundedRectangle(cornerRadius: 3)
                        .fill(colors[i % colors.count])
                        .frame(width: 9, height: 14)
                        .position(
                            x: x,
                            y: animate ? geo.size.height + 30 : -20
                        )
                        .rotationEffect(.degrees(animate ? Double(280 + i * 25) : 0))
                        .opacity(animate ? 0 : 1)
                        .animation(
                            .easeIn(duration: dur).delay(delay),
                            value: animate
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear { animate = true }
    }
}
