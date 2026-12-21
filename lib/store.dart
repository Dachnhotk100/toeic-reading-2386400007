import 'package:flutter/material.dart';

/// Màn hình "Cửa hàng": lưới sản phẩm 2 cột, thanh tiêu đề xanh.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Cửa hàng',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(12),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
        children: const [
          _ProductCard(
            name: 'Tai nghe Bluetooth Pro',
            price: '1.290.000 đ',
            color: Color(0xFFFBC02D),
            image: 'images/8.jpg',
          ),
          _ProductCard(
            name: 'Đồng hồ đeo tay Minimal',
            price: '2.450.000 đ',
            color: Color(0xFFE0E0E0),
            image: 'images/7.png',
          ),
          _ProductCard(
            name: 'Điện thoại 5G Ultra',
            price: '12.990.000 đ',
            color: Color(0xFFECEFF1),
            image: 'images/5.jpg',
          ),
          _ProductCard(
            name: 'Laptop mỏng nhẹ 14 inch',
            price: '18.500.000 đ',
            color: Color(0xFFD7CCC8),
            image: 'images/kiemtra/crypto_vault.png',
          ),
          _ProductCard(
            name: 'Máy ảnh',
            price: '15.900.000 đ',
            color: Color(0xFF263238),
            image: 'images/kiemtra/e_shop.png',
          ),
          _ProductCard(
            name: 'Balo laptop',
            price: '650.000 đ',
            color: Color(0xFF37474F),
            image: 'images/kiemtra/avatar.png',
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.name,
    required this.price,
    required this.color,
    required this.image,
  });

  final String name;
  final String price;
  final Color color;
  final String image;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ảnh sản phẩm
          Expanded(
            child: Container(
              width: double.infinity,
              color: color,
              child: Image.asset(image, fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE53935),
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
