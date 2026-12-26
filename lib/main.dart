import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'notif.dart';
import 'screens_home.dart';
import 'store.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.init();
  await NotifService.instance.init();
  final s = AppState.instance;
  await NotifService.instance.scheduleDaily(s.reminderTime, s.reminderOn);
  runApp(const DeutschApp());
}

class DeutschApp extends StatelessWidget {
  const DeutschApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kGreen, surface: kSand),
      fontFamily: 'Cairo',
      scaffoldBackgroundColor: kSand,
    );
    return MaterialApp(
      title: 'تعلّم الألماني',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: base.textTheme.apply(bodyColor: kInk, displayColor: kInk),
        appBarTheme: const AppBarTheme(backgroundColor: kSand, elevation: 0, centerTitle: true, foregroundColor: kInk),
      ),
      locale: const Locale('ar'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('en')],
      home: const HomeScreen(),
    );
  }
}
