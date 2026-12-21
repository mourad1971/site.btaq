import 'package:flutter/gestures.dart';
import 'theme/app_theme.dart';
import 'services/telemetry_service.dart';
import 'package:flutter/material.dart';
import 'services/api_client.dart';
import 'screens/intro_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final token = await ApiClient.getToken();
  runApp(BtaqApp(loggedIn: token != null));
}

class BtaqApp extends StatelessWidget {
  final bool loggedIn;
  const BtaqApp({super.key, required this.loggedIn});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BTAQ.AI Mobile',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      theme: AppTheme.dark,
      home: IntroScreen(loggedIn: loggedIn),
    );
  }
}

