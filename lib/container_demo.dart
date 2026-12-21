import 'package:flutter/material.dart';

class StackDemo extends StatelessWidget {
  const StackDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          Container(color: Colors.red, width: 400, height: 400),
          Container(color: Colors.green, width: 200, height: 200),
        ],
      ),
    );
  }
}
