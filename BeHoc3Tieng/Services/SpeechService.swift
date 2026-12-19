import AVFoundation
import Foundation
import UIKit

@MainActor
final class SpeechService: NSObject, ObservableObject {
    @Published var speakingLang: SpokenLanguage?
    @Published var speakingItemId: String?

    private let synthesizer = AVSpeechSynthesizer()
    private var utteranceLangMap: [ObjectIdentifier: SpokenLanguage] = [:]
    private var utteranceItemMap: [ObjectIdentifier: String] = [:]
    private var lastUtteranceId: ObjectIdentifier?

    override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
    }

    /// Cấu hình AVAudioSession(.playback) để phát âm NGAY CẢ KHI iPhone/iPad bật nút gạt im lặng!
    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
        } catch {
            // Bỏ qua lỗi kích hoạt phiên âm thanh nếu hệ thống đang bận
        }
    }

    func pickVoice(for lang: SpokenLanguage) -> AVSpeechSynthesisVoice? {
        let allVoices = AVSpeechSynthesisVoice.speechVoices()
        // 1. Ưu tiên giọng đọc tự nhiên của Apple (Enhanced / Premium / Compact theo tên)
        for name in lang.preferredVoiceNames {
            if let match = allVoices.first(where: {
                $0.language.lowercased().hasPrefix(lang.prefix) &&
                $0.name.lowercased().contains(name.lowercased())
            }) {
                return match
            }
        }
        // 2. Khớp đúng mã BCP-47 (vi-VN, ja-JP, en-US)
        if let exact = AVSpeechSynthesisVoice(language: lang.bcp47) {
            return exact
        }
        // 3. Khớp tiền tố ngôn ngữ
        return allVoices.first(where: { $0.language.lowercased().hasPrefix(lang.prefix) })
    }

    func voiceStatus(for lang: SpokenLanguage) -> String? {
        pickVoice(for: lang)?.name
    }

    func stop() {
        utteranceLangMap.removeAll()
        utteranceItemMap.removeAll()
        lastUtteranceId = nil
        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }
        speakingLang = nil
        speakingItemId = nil
    }

    func speak(text: String, lang: SpokenLanguage, itemId: String? = nil, rate: Float = 0.48) {
        guard !text.isEmpty else { return }
        configureAudioSession()
        stop()

        let utterance = makeUtterance(text: text, lang: lang, rate: rate)
        let uid = ObjectIdentifier(utterance)
        utteranceLangMap[uid] = lang
        if let itemId = itemId {
            utteranceItemMap[uid] = itemId
        }
        lastUtteranceId = uid
        speakingLang = lang
        speakingItemId = itemId
        synthesizer.speak(utterance)
    }

    func speakItem(_ item: WordItem, lang: SpokenLanguage, rate: Float = 0.48) {
        speak(text: item.text(for: lang), lang: lang, itemId: item.id, rate: rate)
    }

    func speakAllThree(_ item: WordItem, rate: Float = 0.48) {
        configureAudioSession()
        stop()

        let languages: [SpokenLanguage] = [.vi, .ja, .en]
        for (idx, lang) in languages.enumerated() {
            let utterance = makeUtterance(text: item.text(for: lang), lang: lang, rate: rate)
            utterance.postUtteranceDelay = idx < languages.count - 1 ? 0.35 : 0.0
            let uid = ObjectIdentifier(utterance)
            utteranceLangMap[uid] = lang
            utteranceItemMap[uid] = item.id
            if idx == languages.count - 1 {
                lastUtteranceId = uid
            }
            synthesizer.speak(utterance)
        }
        speakingLang = .vi
        speakingItemId = item.id
    }

    private func makeUtterance(text: String, lang: SpokenLanguage, rate: Float) -> AVSpeechUtterance {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = pickVoice(for: lang) ?? AVSpeechSynthesisVoice(language: lang.bcp47)
        // AVSpeechUtteranceDefaultSpeechRate ~ 0.5
        utterance.rate = min(max(rate, 0.32), 0.62)
        utterance.pitchMultiplier = lang == .ja ? 1.05 : 1.02
        utterance.volume = 1.0
        return utterance
    }

    // MARK: - Haptics
    func hapticLight(enabled: Bool) {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func hapticSuccess(enabled: Bool) {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func hapticError(enabled: Bool) {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}

extension SpeechService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        let uid = ObjectIdentifier(utterance)
        Task { @MainActor in
            if let lang = self.utteranceLangMap[uid] {
                self.speakingLang = lang
            }
            if let itemId = self.utteranceItemMap[uid] {
                self.speakingItemId = itemId
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let uid = ObjectIdentifier(utterance)
        Task { @MainActor in
            self.utteranceLangMap.removeValue(forKey: uid)
            self.utteranceItemMap.removeValue(forKey: uid)
            if self.lastUtteranceId == uid {
                self.speakingLang = nil
                self.speakingItemId = nil
                self.lastUtteranceId = nil
            }
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let uid = ObjectIdentifier(utterance)
        Task { @MainActor in
            self.utteranceLangMap.removeValue(forKey: uid)
            self.utteranceItemMap.removeValue(forKey: uid)
            if self.lastUtteranceId == uid {
                self.speakingLang = nil
                self.speakingItemId = nil
                self.lastUtteranceId = nil
            }
        }
    }
}
