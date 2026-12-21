import 'package:material_ui/material_ui.dart';

class StackDemo extends StatelessWidget {
  const StackDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          Container(color: Colors.red, width: 400, height: 400),
          Positioned(
            top: 0,
            left: 0,
            child: Container(color: Colors.green, width: 200, height: 200),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              color: const Color.fromARGB(255, 23, 56, 164),
              width: 200,
              height: 200,
            ),
          ),
        ],
      ),
    );
  }
}
