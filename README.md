# Bé Học 3 Tiếng — App Native iPhone & iPad (SwiftUI)

Ứng dụng học **100 loài động vật** & **100 đồ vật hàng ngày** với phát âm **3 ngôn ngữ (Tiếng Việt · 日本語 · English)** viết bằng **SwiftUI gốc** cho cả **iPhone và iPad** (Universal App, iOS/iPadOS 16+).

## ✨ Điểm mạnh so với bản web Safari
- Phát âm bằng **`AVSpeechSynthesizer` gốc của Apple** với cấu hình **`AVAudioSession (.playback)`**:
  - **100% không bị Safari chặn âm thanh**
  - **Phát âm rõ ràng kể cả khi iPhone/iPad đang gạt nút im lặng**
  - Chạy **hoàn toàn offline**, không cần mạng internet
- Giao diện tự động co giãn đẹp trên cả **iPhone** (2 cột) lẫn **iPad** (4–5 cột, xoay ngang/dọc).
- Icon app **1024×1024** chuẩn App Store, màn hình mở app không có thanh trình duyệt.

---

## 🚀 Cách xuất file `.ipa` MIỄN PHÍ (không cần máy Mac)

1. Tạo 1 repository mới trên [GitHub](https://github.com/new) (để **Public** sẽ được chạy GitHub Actions macOS miễn phí không giới hạn).
2. Upload toàn bộ nội dung bên trong thư mục **`be-hoc-3-tieng-ios`** lên repo đó *(lưu ý nhớ có cả thư mục `.github/workflows/build-ios.yml`!)*.
   - Nếu kéo-thả trên web GitHub không tải file ẩn `.github`, hãy dùng **GitHub Desktop** (miễn phí trên Windows) hoặc lệnh `git push` để đẩy đủ toàn bộ thư mục `.github`.
3. Mở tab **Actions** trên GitHub → chọn workflow **Build iOS & iPadOS IPA** → bấm **Run workflow** (nếu chưa tự chạy).
4. Chờ khoảng 3–5 phút đến khi dấu tích xanh ✅ → cuộn xuống mục **Artifacts** → tải **`BeHoc3Tieng-IPA.zip`** về máy và giải nén lấy file **`BeHoc3Tieng.ipa`**.

---

## 📲 Cách cài `BeHoc3Tieng.ipa` lên iPhone & iPad (từ Windows, miễn phí)

1. Tải và cài **Sideloadly** trên Windows tại [sideloadly.io](https://sideloadly.io/).
2. Cắm **iPhone** (hoặc **iPad**) vào máy tính bằng cáp USB → bấm **Tin cậy (Trust)** trên màn hình thiết bị.
3. Mở **Sideloadly**:
   - Kéo file **`BeHoc3Tieng.ipa`** vào ô *IPA*.
   - Nhập **Apple ID cá nhân** của bạn *(tài khoản miễn phí bình thường đều dùng được)*.
   - Bấm **Start** → nhập mật khẩu Apple ID khi được hỏi (lần đầu cài).
4. Sau khi cài xong, trên **iPhone / iPad**:
   - Vào **Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị** → chọn email Apple ID của bạn → bấm **Tin cậy (Trust)**.
   - *(Chỉ iOS 16+)* Vào **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển (Developer Mode)** → bật lên và khởi động lại máy.
5. Làm tương tự cho **iPad**! App sẽ nằm ngay trên màn hình chính và hoạt động hoàn toàn offline.

> **Lưu ý với Apple ID miễn phí**: Apple quy định app tự ký miễn phí có hạn **7 ngày** (cài lại qua Sideloadly mất ~20 giây, giữ nguyên dữ liệu đã học). Sideloadly còn hỗ trợ **tự động gia hạn qua Wi-Fi** mỗi khi máy tính và iPhone/iPad cùng mạng.

---

## 💡 Tải giọng đọc Tiếng Việt & Tiếng Nhật hay nhất
Vào **Cài đặt → Trợ năng → Nội dung được đọc → Giọng nói**:
- **Tiếng Việt**: tải giọng **Linh**
- **Tiếng Nhật**: tải giọng **Kyoko** (hoặc **O-Ren**)
- **Tiếng Anh**: tải giọng **Samantha** (thường có sẵn)

## 🖥️ Mở bằng Xcode (nếu có máy Mac)
Chạy `xcodegen generate` trong thư mục dự án, sau đó mở `BeHoc3Tieng.xcodeproj` bằng Xcode và bấm **Run** lên iPhone/iPad.
