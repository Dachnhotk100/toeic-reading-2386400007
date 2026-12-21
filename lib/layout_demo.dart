import 'package:material_ui/material_ui.dart';

class LayoutDemo extends StatelessWidget {
  const LayoutDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Hàng trên: 3 cột với tỉ lệ 2 : 5 : 3
          SizedBox(
            height: 80,
            child: Row(
              children: [
                _HeaderCell(
                  flex: 2,
                  color: const Color(0xFFFFCDD2),
                  icon: Icons.star,
                  iconColor: Colors.red,
                  label: 'Cột 1',
                ),
                _HeaderCell(
                  flex: 5,
                  color: const Color(0xFFC8E6C9),
                  icon: Icons.favorite,
                  iconColor: Colors.green,
                  label: 'Cột 2',
                ),
                _HeaderCell(
                  flex: 3,
                  color: const Color(0xFFBBDEFB),
                  icon: Icons.thumb_up,
                  iconColor: Colors.blue,
                  label: 'Cột 3',
                ),
              ],
            ),
          ),

          // Phần giữa: nền vàng, ngôi sao trắng ở giữa
          const Expanded(
            child: ColoredBox(
              color: Color(0xFFFFC107),
              child: Center(
                child: Icon(Icons.star, color: Colors.white, size: 48),
              ),
            ),
          ),

          // Hàng dưới: 2 chữ
          Container(
            height: 80,
            color: const Color(0xFFFBF5FF),
            child: const Row(
              children: [
                Expanded(
                  child: Text(
                    'Cột 1: Xin chào',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Cột 2: Flutter',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF673AB7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.flex,
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final int flex;
  final Color color;
  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: ColoredBox(
        color: color,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
