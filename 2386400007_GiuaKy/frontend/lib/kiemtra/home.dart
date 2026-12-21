import 'package:flutter/material.dart';

/// ============================================================================
/// FILE LÀM BÀI: home.dart — ĐIỀU HƯỚNG 2 MÀN HÌNH (phong cách Windows Settings)
/// ----------------------------------------------------------------------------
/// Màn 1: Your info         (_YourInfoScreen)
/// Màn 2: Email & accounts  (_EmailAccountsScreen)
/// Sidebar bên trái: bấm "Your info" hoặc "Email & accounts" để chuyển màn hình.
/// ============================================================================

// ----- Bảng màu dùng chung cho cả 2 màn hình -----
const Color _accentBlue = Color(0xFF0067C0); // thanh chọn + link xanh
const Color _sidebarBg = Color(0xFFEFEFEF); // nền sidebar xám nhạt
const Color _subGray = Color(0xFF666666); // chữ phụ (email, Administrator)

// ============================================================================
/// MÀN HÌNH CHỨA SIDEBAR + VÙNG NỘI DUNG (điều hướng qua lại 2 màn hình)
// ============================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Màn hình đang hiển thị: 0 = Your info, 1 = Email & accounts
  int _index = 0;

  // Danh sách menu trong sidebar: icon + nhãn
  final List<MapEntry<IconData, String>> _menu = const [
    MapEntry(Icons.manage_accounts_outlined, 'Your info'),
    MapEntry(Icons.mail_outline, 'Email & accounts'),
    MapEntry(Icons.key_outlined, 'Sign-in options'),
    MapEntry(Icons.work_outline, 'Access work or school'),
    MapEntry(Icons.group_outlined, 'Family & other users'),
    MapEntry(Icons.sync_outlined, 'Sync your settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSidebar(),
          Expanded(
            // IndexedStack giữ trạng thái 2 màn hình khi chuyển qua lại
            child: IndexedStack(
              index: _index,
              children: const [
                YourInfoScreen(),
                EmailAccountsScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------- SIDEBAR BÊN TRÁI -------------------------
  Widget _buildSidebar() {
    return Container(
      width: 350,
      color: _sidebarBg,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // Dòng "Settings" + nút back
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: const [
                Icon(Icons.arrow_back, size: 18, color: Colors.black87),
                SizedBox(width: 12),
                Text('Settings', style: TextStyle(fontSize: 15, color: Colors.black87)),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Dòng "Home"
          _navItem(icon: Icons.home_outlined, label: 'Home', index: -1),
          const SizedBox(height: 14),

          // Ô tìm kiếm "Find a setting"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Find a setting',
                hintStyle: const TextStyle(color: Color(0xFF777777), fontSize: 14),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                suffixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF555555)),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF9C9C9C)),
                  borderRadius: BorderRadius.zero,
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: _accentBlue, width: 1.5),
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Nhóm "Accounts" (chữ đậm)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'Accounts',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),

          // Các mục menu (chỉ mục 0 và 1 chuyển được màn hình)
          for (int i = 0; i < _menu.length; i++)
            _navItem(icon: _menu[i].key, label: _menu[i].value, index: i),
        ],
      ),
    );
  }

  // Một dòng menu; có thanh xanh dọc bên trái khi được chọn
  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final bool canNavigate = index >= 0 && index <= 1;
    final bool selected = index == _index;

    return InkWell(
      onTap: canNavigate ? () => setState(() => _index = index) : null,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: selected ? _accentBlue : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 13), // đệm cho thanh 3px bên trái
            Icon(icon, size: 20, color: const Color(0xFF2B2B2B)),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
/// MÀN HÌNH 1: YOUR INFO (dựng theo ảnh gốc người dùng gửi)
// ============================================================================
class YourInfoScreen extends StatelessWidget {
  const YourInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(48, 36, 48, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your info',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 24),

          // Đại diện ảnh mặc định (vòng tròn xám + icon người)
          const CircleAvatar(
            radius: 90,
            backgroundColor: Color(0xFFE6E6E6),
            child: Icon(Icons.person, size: 120, color: Color(0xFF5A5A5A)),
          ),
          const SizedBox(height: 20),

          // Tên tài khoản + email + vai trò
          const Text(
            'MIN',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'phambinh24012005@gmail.com',
            style: TextStyle(color: _subGray, fontSize: 14),
          ),
          const SizedBox(height: 2),
          const Text(
            'Administrator',
            style: TextStyle(color: _subGray, fontSize: 14),
          ),
          const SizedBox(height: 28),

          // Dòng mô tả + link quản lý tài khoản
          const Text(
            'Billing info, family settings, subscriptions, security settings, and more',
            style: TextStyle(fontSize: 15, color: Color(0xFF222222)),
          ),
          const SizedBox(height: 8),
          _blueLink('Manage my Microsoft account'),
          const SizedBox(height: 22),

          // Xác minh danh tính
          const Text(
            'You need to verify your identity.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 6),
          _blueLink('Verify'),
          const SizedBox(height: 22),
          _blueLink('Stop signing in to all Microsoft apps automatically'),
          const SizedBox(height: 36),

          // Mục "Create your picture"
          const Text('Create your picture', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 16),
          _pictureRow(Icons.camera_alt_outlined, 'Camera'),
          const SizedBox(height: 10),
          _pictureRow(Icons.insert_drive_file_outlined, 'Browse for one'),
        ],
      ),
    );
  }

  // Link chữ xanh (giống link trong Settings)
  Widget _blueLink(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: GestureDetector(
        onTap: () {}, // TODO: gắn hành động khi bấm link
        child: Text(
          text,
          style: const TextStyle(color: _accentBlue, fontSize: 15),
        ),
      ),
    );
  }

  // Dòng chọn ảnh: icon + nhãn (Camera / Browse for one)
  Widget _pictureRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 30, color: Colors.black87),
          const SizedBox(width: 18),
          Text(label, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}

// ============================================================================
/// MÀN HÌNH 2: EMAIL & ACCOUNTS (cùng phong cách, dùng cho điều hướng)
// ============================================================================
class EmailAccountsScreen extends StatelessWidget {
  const EmailAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(48, 36, 48, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Email & accounts',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 24),

          const Text(
            'Email accounts',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          _accountCard(),
          const SizedBox(height: 20),

          _blueLink('Add a Microsoft account'),
          _blueLink('Add a work or school account'),
          const SizedBox(height: 32),

          const Text(
            'Accounts used by other apps',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text(
            'No accounts used by other apps.',
            style: TextStyle(color: _subGray, fontSize: 14),
          ),
          const SizedBox(height: 12),
          _blueLink('Add'),
        ],
      ),
    );
  }

  // Thẻ tài khoản đang đăng nhập
  Widget _accountCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDDDDDD)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xFFE6E6E6),
            child: Icon(Icons.person, size: 28, color: Color(0xFF5A5A5A)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('MIN', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                SizedBox(height: 2),
                Text(
                  'phambinh24012005@gmail.com',
                  style: TextStyle(color: _subGray, fontSize: 13),
                ),
              ],
            ),
          ),
          TextButton(onPressed: () {}, child: const Text('Manage')),
        ],
      ),
    );
  }

  // Link chữ xanh
  Widget _blueLink(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: () {}, // TODO: gắn hành động khi bấm link
        child: Text(
          text,
          style: const TextStyle(color: _accentBlue, fontSize: 15),
        ),
      ),
    );
  }
}
