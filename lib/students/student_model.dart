/// Mô hình dữ liệu một sinh viên nhận từ Backend API.
class Student {
  const Student({
    required this.maSv,
    required this.hoTen,
    required this.ngaySinh,
    required this.gioiTinh,
    required this.lop,
    required this.nganh,
    required this.email,
    required this.soDienThoai,
    required this.gpa,
  });

  final String maSv;
  final String hoTen;
  final String ngaySinh;
  final String gioiTinh;
  final String lop;
  final String nganh;
  final String email;
  final String soDienThoai;
  final double gpa;

  /// Chuyển JSON từ API Python sang đối tượng [Student].
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      maSv: (json['ma_sv'] ?? '').toString(),
      hoTen: (json['ho_ten'] ?? '').toString(),
      ngaySinh: (json['ngay_sinh'] ?? '').toString(),
      gioiTinh: (json['gioi_tinh'] ?? '').toString(),
      lop: (json['lop'] ?? '').toString(),
      nganh: (json['nganh'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      soDienThoai: (json['so_dien_thoai'] ?? '').toString(),
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
