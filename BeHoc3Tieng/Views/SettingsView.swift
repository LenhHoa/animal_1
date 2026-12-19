import SwiftUI

struct SettingsView: View {
    let onStudyFavorites: () -> Void

    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var activeItem: WordItem?
    @State private var confirmReset = false

    private let columns = [
        GridItem(.adaptive(minimum: 130, maximum: 180), spacing: 10)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Progress panel
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tiến độ học tập")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))

                        progressRow(
                            title: "🦁 Động vật",
                            value: store.learnedAnimalsCount,
                            total: max(store.animals.count, 1),
                            colors: [AppTheme.coral, Color(hex: "#FF9B6A")]
                        )
                        progressRow(
                            title: "🚗 Đồ vật",
                            value: store.learnedObjectsCount,
                            total: max(store.objects.count, 1),
                            colors: [AppTheme.blue, Color(hex: "#5BC0FF")]
                        )

                        HStack(spacing: 8) {
                            miniStat("⭐ \(store.stars)", label: "sao")
                            miniStat("❤️ \(store.favorites.count)", label: "yêu thích")
                            miniStat("🏆 \(store.bestStreak)", label: "chuỗi đúng")
                        }
                    }
                    .panelStyle()

                    // Favorites panel
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Danh sách yêu thích")
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                            Spacer()
                            if !store.favoriteItems.isEmpty {
                                Button("🃏 Học thẻ") {
                                    onStudyFavorites()
                                }
                                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.blue)
                            }
                        }

                        if store.favoriteItems.isEmpty {
                            Text("Chưa có mục yêu thích nào. Chạm ⭐ ở bất kỳ thẻ nào để lưu lại nhé!")
                                .font(.system(size: 13.5, weight: .medium, design: .rounded))
                                .foregroundColor(AppTheme.inkMuted)
                        } else {
                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(store.favoriteItems) { item in
                                    WordGridCard(item: item, isCompact: true) {
                                        activeItem = item
                                    }
                                }
                            }
                        }
                    }
                    .panelStyle()

                    // Voice & App Settings
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Cài đặt phát âm")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tốc độ đọc")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.inkSoft)
                            HStack(spacing: 8) {
                                ForEach(SpeechSpeed.allCases) { speed in
                                    let active = store.speed == speed
                                    Button {
                                        store.speed = speed
                                        speech.speak(text: "Xin chào!", lang: .vi, rate: speed.rate)
                                    } label: {
                                        Text(speed.label)
                                            .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                                            .foregroundColor(active ? .white : AppTheme.inkSoft)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(active ? AppTheme.ink : AppTheme.surfaceMuted)
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Toggle(isOn: $store.hapticsEnabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Rung phản hồi (Haptics)")
                                    .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                                Text("Rung nhẹ khi chạm thẻ và trả lời đúng/sai")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundColor(AppTheme.inkMuted)
                            }
                        }
                        .tint(AppTheme.mint)

                        Toggle(isOn: $store.showRomaji) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Hiện phiên âm Romaji tiếng Nhật")
                                    .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                                Text("Ví dụ: いぬ · inu")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundColor(AppTheme.inkMuted)
                            }
                        }
                        .tint(AppTheme.mint)

                        // Native Voice Check
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Giọng đọc sẵn có trên máy")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.inkSoft)
                            HStack(spacing: 6) {
                                ForEach(SpokenLanguage.allCases) { lang in
                                    let name = speech.voiceStatus(for: lang)
                                    Text("\(name != nil ? "✓" : "!") \(lang.shortName)")
                                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                                        .foregroundColor(name != nil ? AppTheme.mintDark : AppTheme.danger)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(name != nil ? AppTheme.mintSoft : Color(hex: "#FEF2F2"))
                                        .clipShape(Capsule())
                                }
                            }
                            Text("💡 App dùng AVSpeechSynthesizer gốc của Apple (phát âm kể cả khi gạt im lặng). Để giọng hay nhất: vào Cài đặt → Trợ năng → Nội dung được đọc → Giọng nói → tải Tiếng Việt & Tiếng Nhật miễn phí.")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(AppTheme.inkSoft)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppTheme.surfaceMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .panelStyle()

                    // Reset
                    Button(role: .destructive) {
                        confirmReset = true
                    } label: {
                        Text("Đặt lại tiến độ học tập")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.danger)
                            .padding(.vertical, 10)
                    }
                }
                .frame(maxWidth: 680)
                .padding(16)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Cài đặt")
            .sheet(item: $activeItem) { item in
                WordDetailSheet(item: item)
                    .environmentObject(store)
                    .environmentObject(speech)
            }
            .confirmationDialog(
                "Đặt lại toàn bộ tiến độ, số sao và danh sách yêu thích?",
                isPresented: $confirmReset,
                titleVisibility: .visible
            ) {
                Button("Đặt lại tất cả", role: .destructive) {
                    store.resetAll()
                }
                Button("Hủy", role: .cancel) {}
            }
        }
    }

    private func progressRow(title: String, value: Int, total: Int, colors: [Color]) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Spacer()
                Text("\(value) / \(total)")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppTheme.ink.opacity(0.08))
                    Capsule()
                        .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * CGFloat(value) / CGFloat(total))
                }
            }
            .frame(height: 10)
        }
    }

    private func miniStat(_ value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.ink)
            Text(label)
                .font(.system(size: 11.5, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(AppTheme.surfaceMuted)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private extension View {
    func panelStyle() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(AppTheme.ink.opacity(0.08), lineWidth: 1.5)
            )
            .shadow(color: AppTheme.ink.opacity(0.06), radius: 10, y: 4)
    }
}
