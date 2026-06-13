import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'home_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id', null);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: const EmmaApp(),
    ),
  );
}

class EmmaApp extends StatefulWidget {
  const EmmaApp({super.key});

  @override
  State<EmmaApp> createState() => _EmmaAppState();
}

class _EmmaAppState extends State<EmmaApp> {
  bool _showHome = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMMA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: _showHome
          ? const HomeWrapper()
          : SplashScreen(
              onFinish: () => setState(() => _showHome = true),
            ),
    );
  }
}
