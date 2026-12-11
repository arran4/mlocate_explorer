import 'package:material_ui/material_ui.dart';

import 'screens/file_picker_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'mlocate DB Explorer',
      theme: ThemeData(primarySwatch: Colors.blue),
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
      home: const FilePickerScreen(),
    );
  }
}
