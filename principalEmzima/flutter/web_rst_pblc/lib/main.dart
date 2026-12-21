import 'package:material_ui/material_ui.dart';
import 'screens/home_screen.dart';
import 'theme/onestate_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OnEstate · Main message ',
      debugShowCheckedModeBanner: false,
      theme: buildAxiomaTheme(),
      home: const HomeScreen(),
    );
  }
}

