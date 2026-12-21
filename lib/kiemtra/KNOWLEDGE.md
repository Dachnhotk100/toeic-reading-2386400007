# Bộ nhớ tri thức: Bài kiểm tra giữa kỳ (TOEIC Reading)

Dùng file này làm phần "Project knowledge" trong Claude Desktop. Cập nhật khi có thay đổi.

## 1. Sinh viên
- MSSV: 2386400007
- Họ và tên: Phạm Nguyễn Quốc Bình
- Lớp: 23DKHA1
- Tiền tố tag trong file Word: `[2386400007_ABC]`
- Tên file báo cáo: `2386400007_PhamNguyenQuocBinh.docx`

## 2. Đề bài (tóm tắt)
Xây dựng ứng dụng thi TOEIC Reading, 3 phần:
- **Backend (web cho giảng viên)**: upload file .docx đề thi, kiểm tra định dạng (sai thì không lưu, báo lỗi), xem trước, chỉnh sửa, xuất bản đề, thống kê (số lượt thi, điểm trung bình, top 10 câu sai nhiều nhất). Dùng Microsoft SQL Server.
- **Frontend (app di động cho sinh viên)**: danh sách đề (tên, thời gian, số câu), làm bài với đếm ngược 75 phút, chọn/hủy đáp án, cảnh báo sắp hết giờ, tự nộp và khóa khi hết giờ, xác nhận trước khi nộp, chấm điểm tự động, hiển thị kết quả. Chạy trên máy ảo.
- **Thiết kế**: Figma hoặc Google Stitch, mỗi phần (giảng viên, sinh viên) có link riêng. Sau đó phải code giao diện từ thiết kế.
- **Đề PDF**: cấu trúc Part 5 (câu độc lập), Part 6 (chỗ trống trong bài đọc), Part 7 (bài đọc dài nhiều câu hỏi).

## 3. Tags trong file Word (bắt buộc)
Mỗi tag bắt đầu bằng mã sinh viên, ví dụ `[2386400007_ABC]`:
a) nội dung đề và nội dung câu trả lời
b) đáp án đúng
c) gợi ý câu trả lời
d) tag cho phép hoán vị câu hỏi
e) tag cho phép hoán vị câu trả lời

## 4. Thang điểm
File Word 1 · CSDL 1 · Upload và tạo đề 1.5 · Sửa đề 0.5 · Danh sách đề và thống kê 1 · Làm bài + link thiết kế 3 · Kết quả 1 · Giao diện 1.

## 5. Nộp bài
File Word đề có tag · File Word báo cáo · Source code lên GitHub · Video demo full screen lên Google Drive · Link Figma/Stitch.

## 6. Môi trường
- Windows 10 Pro. Flutter SDK: `D:\flutter`. Python hệ thống: 3.11 (template cần ≥ 3.14).
- Project Flutter: `d:\dartne\filelam\flutter_application_1`
- Lệnh chạy app sinh viên: `flutter run -d chrome -t lib/kiemtra/main.dart`
- Template web (chưa quyết định dùng): `D:\full-stack-fastapi-template-0.12.0` (FastAPI, React, mặc định PostgreSQL).
- SQL Server local: server `.\SERVER`, xác thực SQL Server, user `sa`. **Không ghi mật khẩu vào file này.** Mật khẩu nên để trong file `.env` riêng, không đưa lên GitHub.
- Máy ảo: chưa cài (dự kiến Android Emulator).
- Figma (đã tạo, bước 1):
  - Giảng viên (web): https://www.figma.com/design/A4aA2S0AXYccEc0YGNipqb
  - Sinh viên (mobile): https://www.figma.com/design/tABhn20gePr6G9QqO248cC

## 7. Trạng thái làm bài
Backend (template FastAPI, SQL Server ToeicDB), thư mục `D:\full-stack-fastapi-template-0.12.0\backend\app`:
- `exam_models.py`, `docx_parser.py`, `api/routes/exams.py`, `static/teacher.html`, route `/teacher` trong `main.py`. Chạy: `uv run fastapi dev app/main.py`. Trang giảng viên: http://localhost:8000/teacher
- Chuỗi kết nối nằm trong `.env` (DATABASE_URL, mssql+pyodbc). Không ghi mật khẩu vào file này.
- Đã chạy thật: upload đề 100 câu, publish, nộp bài, thống kê, tiếng Việt đúng dấu.

App sinh viên (Flutter) trong `lib/kiemtra/`:
- `main.dart` mở `ExamListScreen`; `exam_list_screen.dart` (danh sách đề); `exam_screen.dart` (làm bài + kết quả); `api.dart` (gọi API, gói `http` đã có sẵn trong pubspec).
- CHƯA chạy thử `flutter analyze` và `flutter run` (mã viết nhưng chưa được kiểm tra trên máy).
- File đề: `2386400007_DeThi_ToeicReading.docx`; báo cáo: `2386400007_PhamNguyenQuocBinh.docx` (cần chèn ảnh chụp màn hình).
- `lib/kiemtra/backend/` là API cũ tự viết, KHÔNG dùng nữa (đổi tên thành `_to_delete`).

## 8. Quy tắc làm việc
- Các file bài kiểm tra chỉ nằm trong `lib/kiemtra/` (ảnh trong `images/kiemtra/`). Không tạo file ngoài thư mục này trừ khi được yêu cầu rõ.
- Không sửa `lib/main.dart` ngoài việc cần thiết.
- Báo cáo: sửa bằng script `scratchpad\build_report.py`, sinh ra file `.docx` trong thư mục project.

## 9. Việc đang chờ
- Chạy `flutter analyze lib\kiemtra` và `flutter run -d chrome -t lib/kiemtra/main.dart`, sửa lỗi nếu có.
- Đổi tên `lib\kiemtra\backend` thành `_to_delete`.
- Chụp ảnh màn hình chèn vào báo cáo; quay video demo full screen; đẩy source lên GitHub; video lên Google Drive.
- Máy ảo Android Emulator chưa cài (app chạy tạm trên Chrome; trên emulator địa chỉ API tự đổi sang 10.0.2.2).
