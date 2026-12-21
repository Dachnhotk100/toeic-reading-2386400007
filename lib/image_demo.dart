import 'package:material_ui/material_ui.dart';

class ImageDemo extends StatelessWidget {
  const ImageDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 300,
        height: 300,
        child: ClipOval(
          child: Image.asset("images/5.jpg", fit: BoxFit.cover),
        ),
      ),
    );
  }
}
