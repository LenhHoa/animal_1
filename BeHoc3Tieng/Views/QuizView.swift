import SwiftUI

enum QuizLangMode: String, CaseIterable, Identifiable {
    case vi, ja, en, mix
    var id: String { rawValue }
    var label: String {
        switch self {
        case .vi: return "🇻🇳 Việt"
        case .ja: return "🇯🇵 日本語"
        case .en: return "🇬🇧 English"
        case .mix: return "🎲 Trộn"
        }
    }
}

enum QuizTopicMode: String, CaseIterable, Identifiable {
    case animal, object, all
    var id: String { rawValue }
    var label: String {
        switch self {
        case .animal: return "🦁 Động vật"
        case .object: return "🚗 Đồ vật"
        case .all: return "🌈 Hỗn hợp"
        }
    }
}

enum QuizPhase {
    case setup
    case playing
    case result
}

struct QuizView: View {
    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var phase: QuizPhase = .setup
    @State private var langMode: QuizLangMode = .vi
    @State private var topicMode: QuizTopicMode = .animal
    @State private var questionLimit: Int = 10 // 0 = endless

    @State private var pool: [WordItem] = []
    @State private var cursor = 0
    @State private var questionIndex = 0
    @State private var correctCount = 0
    @State private var streak = 0
    @State private var earnedStars = 0
    @State private var currentItem: WordItem?
    @State private var currentLang: SpokenLanguage = .vi
    @State private var options: [WordItem] = []
    @State private var pickedId: String?
    @State private var showHint = false
    @State private var confettiTrigger = false

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: 16) {
                        switch phase {
                        case .setup: setupCard
                        case .playing: playingCard
                        case .result: resultCard
                        }
                    }
                    .frame(maxWidth: 560)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                }
                .background(AppTheme.background.ignoresSafeArea())

                if confettiTrigger {
                    ConfettiView()
                }
            }
            .navigationTitle("Trò chơi")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    StarBadge(count: store.stars)
                }
            }
        }
    }

    // MARK: - Setup
    private var setupCard: some View {
        VStack(spacing: 18) {
            VStack(spacing: 8) {
                Text("🎧").font(.system(size: 62))
                Text("Nghe & Đoán Hình")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.ink)
                Text("Nghe phát âm và chọn đúng hình minh họa để nhận sao vàng!")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(AppTheme.inkSoft)
                    .multilineTextAlignment(.center)
                Text("🏆 Kỷ lục: \(store.bestStreak) câu đúng liên tiếp")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: "#B45309"))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(AppTheme.amberSoft)
                    .clipShape(Capsule())
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Chọn ngôn ngữ nghe")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.inkSoft)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(QuizLangMode.allCases) { mode in
                        segButton(mode.label, active: langMode == mode) {
                            langMode = mode
                            speech.hapticLight(enabled: store.hapticsEnabled)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Chọn chủ đề")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.inkSoft)
                HStack(spacing: 8) {
                    ForEach(QuizTopicMode.allCases) { mode in
                        segButton(mode.label, active: topicMode == mode) {
                            topicMode = mode
                            speech.hapticLight(enabled: store.hapticsEnabled)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Số câu hỏi")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.inkSoft)
                HStack(spacing: 8) {
                    ForEach([10, 20, 0], id: \.self) { count in
                        segButton(count == 0 ? "Vô tận" : "\(count) câu", active: questionLimit == count) {
                            questionLimit = count
                            speech.hapticLight(enabled: store.hapticsEnabled)
                        }
                    }
                }
            }

            Button {
                startQuiz()
            } label: {
                Text("🚀 Bắt đầu chơi")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(LinearGradient(colors: [AppTheme.blue, Color(hex: "#58A6FF")], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: AppTheme.blue.opacity(0.32), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(AppTheme.ink.opacity(0.08), lineWidth: 1.5))
        .shadow(color: AppTheme.ink.opacity(0.07), radius: 12, y: 5)
    }

    // MARK: - Playing
    private var playingCard: some View {
        VStack(spacing: 16) {
            HStack {
                Button("← Thoát") {
                    speech.stop()
                    phase = .setup
                }
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.inkSoft)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(AppTheme.surfaceMuted)
                .clipShape(Capsule())

                Spacer()
                Text(questionLimit > 0 ? "Câu \(questionIndex) / \(questionLimit)" : "Câu \(questionIndex)")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.inkSoft)
                Spacer()

                Text("🔥 \(streak)")
                    .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: "#C2410C"))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Color(hex: "#FFF0E0"))
                    .clipShape(Capsule())
            }

            // Prompt speaker box
            VStack(spacing: 12) {
                Text("\(currentLang.flag) \(currentLang.fullName)")
                    .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.inkSoft)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Capsule())

                Button {
                    playPrompt(slow: false)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.3.fill")
                        Text("Nghe từ")
                    }
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 14)
                    .background(LinearGradient(colors: [AppTheme.coral, Color(hex: "#FF8E53")], startPoint: .leading, endPoint: .trailing))
                    .clipShape(Capsule())
                    .shadow(color: AppTheme.coral.opacity(0.32), radius: 8, y: 4)
                }
                .buttonStyle(.plain)

                HStack(spacing: 10) {
                    Button("🐢 Nghe chậm") { playPrompt(slow: true) }
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.inkSoft)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.white)
                        .clipShape(Capsule())

                    Button("💡 Gợi ý") { showHint = true }
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.inkSoft)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.white)
                        .clipShape(Capsule())
                }

                if showHint, let item = currentItem {
                    Text("Gợi ý: \(item.hint.isEmpty ? item.sound : item.hint)")
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#B45309"))
                        .multilineTextAlignment(.center)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.amberSoft)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(LinearGradient(colors: [Color(hex: "#F5F9FF"), Color(hex: "#FFF6EE")], startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            // 2x2 Options
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(options) { opt in
                    optionCard(opt)
                }
            }

            // Feedback + Next
            if let picked = pickedId, let answer = currentItem {
                let isCorrect = picked == answer.id
                VStack(spacing: 12) {
                    VStack(spacing: 4) {
                        Text(isCorrect ? "🎉 Chính xác! +\(streak >= 3 ? 2 : 1) ⭐" : "🙈 Chưa đúng rồi! Đáp án là:")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundColor(isCorrect ? AppTheme.mintDark : AppTheme.danger)
                        Text("\(answer.emoji) 🇻🇳 \(answer.vi) · 🇯🇵 \(answer.jaDisplay) · 🇬🇧 \(answer.en)")
                            .font(.system(size: 13.5, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.ink)
                            .multilineTextAlignment(.center)
                    }
                    Button {
                        nextQuestion()
                    } label: {
                        Text(questionLimit > 0 && questionIndex >= questionLimit ? "Xem kết quả 🏆" : "Câu tiếp theo →")
                            .font(.system(size: 16, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(AppTheme.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
                .background(AppTheme.surfaceMuted)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(AppTheme.ink.opacity(0.08), lineWidth: 1.5))
        .shadow(color: AppTheme.ink.opacity(0.07), radius: 12, y: 5)
    }

    private func optionCard(_ opt: WordItem) -> some View {
        let answered = pickedId != nil
        let isCorrectOpt = opt.id == currentItem?.id
        let isPicked = opt.id == pickedId

        let borderColor: Color = {
            if !answered { return AppTheme.ink.opacity(0.08) }
            if isCorrectOpt { return AppTheme.mint }
            if isPicked { return AppTheme.danger }
            return Color.clear
        }()

        return Button {
            handleAnswer(opt.id)
        } label: {
            VStack(spacing: 6) {
                Text(opt.emoji)
                    .font(.system(size: 62))
                    .shadow(color: AppTheme.ink.opacity(0.12), radius: 6, y: 4)
                if answered {
                    Text(opt.vi)
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.ink)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 136)
            .background(answered && isCorrectOpt ? AppTheme.mintSoft : opt.backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(borderColor, lineWidth: answered ? 3 : 1.5)
            )
            .opacity(answered && !isCorrectOpt && !isPicked ? 0.45 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(answered)
    }

    // MARK: - Result
    private var resultCard: some View {
        let acc = questionIndex > 0 ? Int(round(Double(correctCount) / Double(questionIndex) * 100)) : 0
        return VStack(spacing: 18) {
            VStack(spacing: 8) {
                Text(acc >= 80 ? "🏆" : acc >= 50 ? "🌟" : "💪")
                    .font(.system(size: 66))
                Text(acc >= 80 ? "Bé quá xuất sắc!" : acc >= 50 ? "Làm tốt lắm!" : "Cố lên bé ơi!")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                Text("Bé đã hoàn thành lượt chơi.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(AppTheme.inkSoft)
            }

            HStack(spacing: 10) {
                statBox("\(correctCount)/\(questionIndex)", label: "Câu đúng")
                statBox("\(acc)%", label: "Chính xác")
                statBox("+\(earnedStars)", label: "Sao thưởng")
            }

            Button {
                startQuiz()
            } label: {
                Text("🔁 Chơi lại")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(AppTheme.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(.plain)

            Button("Đổi chủ đề") {
                phase = .setup
            }
            .font(.system(size: 15, weight: .heavy, design: .rounded))
            .foregroundColor(AppTheme.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(AppTheme.surfaceMuted)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .padding(22)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: AppTheme.ink.opacity(0.07), radius: 12, y: 5)
    }

    private func segButton(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(active ? .white : AppTheme.inkSoft)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(active ? AppTheme.ink : AppTheme.surfaceMuted)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func statBox(_ value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.ink)
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppTheme.surfaceMuted)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Logic
    private func startQuiz() {
        let base: [WordItem]
        switch topicMode {
        case .animal: base = store.animals
        case .object: base = store.objects
        case .all: base = store.allItems
        }
        pool = base.shuffled()
        cursor = 0
        questionIndex = 0
        correctCount = 0
        streak = 0
        earnedStars = 0
        phase = .playing
        nextQuestion()
    }

    private func nextQuestion() {
        if questionLimit > 0 && questionIndex >= questionLimit {
            finishQuiz()
            return
        }
        if cursor >= pool.count {
            pool.shuffle()
            cursor = 0
        }
        let answer = pool[cursor]
        cursor += 1

        let others = store.allItems.filter { $0.id != answer.id && $0.group == answer.group }
        let sameCat = others.filter { $0.category == answer.category }.shuffled()
        let diffCat = others.filter { $0.category != answer.category }.shuffled()
        let distractors = Array((sameCat.prefix(2) + diffCat).prefix(3))

        currentItem = answer
        options = ([answer] + distractors).shuffled()
        currentLang = {
            switch langMode {
            case .vi: return .vi
            case .ja: return .ja
            case .en: return .en
            case .mix: return SpokenLanguage.allCases.randomElement() ?? .vi
            }
        }()
        pickedId = nil
        showHint = false
        questionIndex += 1
        playPrompt(slow: false)
    }

    private func playPrompt(slow: Bool) {
        guard let item = currentItem else { return }
        let rate: Float = slow ? 0.34 : store.speed.rate
        speech.speakItem(item, lang: currentLang, rate: rate)
    }

    private func handleAnswer(_ picked: String) {
        guard pickedId == nil, let answer = currentItem else { return }
        pickedId = picked
        if picked == answer.id {
            correctCount += 1
            streak += 1
            let bonus = streak >= 3 ? 2 : 1
            earnedStars += bonus
            store.addStars(bonus)
            store.recordStreak(streak)
            speech.hapticSuccess(enabled: store.hapticsEnabled)
            if streak % 3 == 0 {
                fireConfetti()
            }
        } else {
            streak = 0
            speech.hapticError(enabled: store.hapticsEnabled)
        }
    }

    private func finishQuiz() {
        speech.stop()
        phase = .result
        let acc = questionIndex > 0 ? Int(round(Double(correctCount) / Double(questionIndex) * 100)) : 0
        if acc >= 80 {
            fireConfetti()
            speech.hapticSuccess(enabled: store.hapticsEnabled)
        }
    }

    private func fireConfetti() {
        confettiTrigger = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            confettiTrigger = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                confettiTrigger = false
            }
        }
    }
}
