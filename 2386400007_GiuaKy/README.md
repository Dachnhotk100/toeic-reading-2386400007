# Ứng dụng thi TOEIC Reading — 2386400007

Sinh viên: **Phạm Nguyễn Quốc Bình** — MSSV: **2386400007** — Lớp: **23DKHA1**

## Cấu trúc thư mục
- `backend/`: FastAPI + SQLModel + Microsoft SQL Server (`ToeicDB`) + trang giảng viên (`app/static/teacher.html`). Cấu hình kết nối mẫu nằm ở `.env.example` (không đính kèm mật khẩu `.env`).
- `frontend/`: Ứng dụng di động sinh viên (Flutter), mã nguồn chính ở `lib/kiemtra/` (chạy: `flutter run -t lib/kiemtra/main.dart`).

## Liên kết
- GitHub: https://github.com/Dachnhotk100/toeic-reading-2386400007
- Figma giảng viên (web): https://www.figma.com/design/A4aA2S0AXYccEc0YGNipqb
- Figma sinh viên (mobile): https://www.figma.com/design/tABhn20gePr6G9QqO248cC
- File đề thi Word có tag: `frontend/lib/kiemtra/2386400007_DeThi_ToeicReading.docx`

## Ghi chú
- Các tag `HOANVICAUHOI` và `HOANVICAUTRALOI` đã được lưu trong CSDL (`AllowPermuteQ`, `AllowPermuteA`), trả về qua API và tự động áp dụng khi sinh viên làm bài (hoán vị câu hỏi độc lập Part 5 và thứ tự đáp án A–D, giữ nguyên chấm điểm và hiển thị lại đúng thứ tự khi xem lại đáp án).
