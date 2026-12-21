import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MessagesScreen(),
  ));
}

/// Dữ liệu một cuộc trò chuyện trong danh sách tin nhắn.
class _Chat {
  const _Chat({
    required this.name,
    required this.message,
    required this.color,
    this.initials,
    this.isGroup = false,
    this.highlighted = false,
  });

  final String name;
  final String message;
  final Color color;
  final String? initials; // Chữ viết tắt trong avatar (nếu không phải nhóm)
  final bool isGroup; // Nhóm thì avatar hiện icon nhóm
  final bool highlighted; // Dòng được tô nền xám nhạt
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  static const _chats = [
    _Chat(
      name: 'Nhóm lớp CMP177',
      message: 'Thầy đã gửi bài tập ListView lên LMS rồi nhé!',
      color: Color(0xFF2196F3),
      isGroup: true,
    ),
    _Chat(
      name: 'Nguyễn Minh Anh',
      message: 'Chiều nay mấy giờ mình họp nhóm vậy bạn?',
      color: Color(0xFFE91E63),
      initials: 'MA',
    ),
    _Chat(
      name: 'Đồ án Flutter',
      message: 'Tuấn: Mình vừa push giao diện trang chủ lên GitHub.',
      color: Color(0xFF3F51B5),
      isGroup: true,
    ),
    _Chat(
      name: 'Trần Hoàng Nam',
      message: 'Ok nhé, để tối mình kiểm tra lại phần API.',
      color: Color(0xFF009688),
      initials: 'HN',
    ),
    _Chat(
      name: 'Lê Thảo Vy',
      message: 'Bạn gửi giúp mình slide buổi 3 với nha.',
      color: Color(0xFFFF9800),
      initials: 'TV',
    ),
    _Chat(
      name: 'Phạm Quốc Bảo',
      message: 'Cảm ơn bạn nhiều nha!',
      color: Color(0xFF4CAF50),
      initials: 'QB',
      highlighted: true,
    ),
    _Chat(
      name: 'CLB Lập trình Mobile',
      message: 'Thông báo lịch workshop cuối tuần này.',
      color: Color(0xFF673AB7),
      isGroup: true,
    ),
    _Chat(
      name: 'Đỗ Khánh Linh',
      message: 'Đã gửi một hình ảnh.',
      color: Color(0xFF00BCD4),
      initials: 'KL',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        centerTitle: true,
        title: const Text(
          'Tin nhắn',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
      body: ListView.separated(
        itemCount: _chats.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, indent: 88, color: Color(0xFFE0E0E0)),
        itemBuilder: (context, index) {
          final chat = _chats[index];
          return Container(
            color: chat.highlighted ? const Color(0xFFF5F5F5) : Colors.white,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: chat.color,
                child: chat.isGroup
                    ? const Icon(Icons.group, color: Colors.white, size: 26)
                    : Text(
                        chat.initials!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
              ),
              title: Text(
                chat.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  chat.message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
}
