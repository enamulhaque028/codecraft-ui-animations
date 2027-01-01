import 'package:material_ui/material_ui.dart';

import 'product_screen.dart';

void main() {
  runApp(const LomaApp());
}

class LomaApp extends StatelessWidget {
  const LomaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loma One',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Onest'),
      home: const ProductScreen(),
    );
  }
}
