# TOEIC Reading - Bài kiểm tra giữa kỳ

Sinh viên: Phạm Nguyễn Quốc Bình - MSSV 2386400007 - Lớp 23DKHA1

Hệ thống thi TOEIC Reading (100 câu, 75 phút) gồm:
- **Web giáo viên** (FastAPI + SQL Server): nhập đề từ file Word có tag, xem trước và sửa, xuất bản, thống kê.
- **App sinh viên** (Flutter): chọn đề, làm bài có đồng hồ đếm ngược, nộp bài, xem kết quả.

## Cấu trúc
- `backend/` : máy chủ FastAPI và trang giáo viên (`/teacher`).
- `lib/kiemtra/` : mã nguồn app sinh viên Flutter.
- `2386400007_DeThi_ToeicReading.docx` : đề thi đã gắn tag `[2386400007_...]`.
- `schema.sql` : cấu trúc cơ sở dữ liệu `ToeicDB`.

## Chạy backend
1. Cài SQL Server, tạo database `ToeicDB` bằng `schema.sql`.
2. Trong `backend/`, tạo file `.env` (không đưa lên GitHub) chứa thông tin kết nối SQL Server của bạn.
3. Chạy: `uv run fastapi dev app/main.py`
4. Trang giáo viên: http://localhost:8000/teacher

## Chạy app sinh viên
- Chrome: `flutter run -d chrome -t lib/kiemtra/main.dart`
- Máy ảo Android: `flutter run -t lib/kiemtra/main.dart` (app tự dùng địa chỉ `10.0.2.2:8000`).
- Đổi địa chỉ máy chủ: thêm `--dart-define=API_BASE=http://<IP>:8000/api/v1`.

## Quy tắc tag trong file Word
`[MASV_NOIDUNG]`, `[MASV_DAPAN]`, `[MASV_GOIY]`, `[MASV_HOANVICAUHOI]`, `[MASV_HOANVICAUTRALOI]`
Mỗi dòng: `[MASV_LOẠI] MÃ_CÂU: GIÁ_TRỊ`. File sai định dạng sẽ bị từ chối, không lưu vào CSDL và hiện danh sách lỗi.

## Thiết kế Figma
- Giảng viên (web): https://www.figma.com/design/A4aA2S0AXYccEc0YGNipqb
- Sinh viên (mobile): https://www.figma.com/design/tABhn20gePr6G9QqO248cC
