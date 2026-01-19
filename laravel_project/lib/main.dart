import 'package:flutter/material.dart';
import 'package:laravel_project/widgets/home.dart';
import 'package:provider/provider.dart';
import 'providers/counterProvider.dart';

Future main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => Counter())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Questrial'),
      // initialRoute: _auth.currentUser == null ? '/login' : '/home',
      // routes: {
      //   '/login': (context) => LoginPage(),
      //   '/home': (context) => HomePage(),
      //   // '/phone': (context) => PhoneGetterPage(),
      //   // '/otp': (context) => PhoneOTP(),
      // },
      // home: AuthService().handleAuthState(),
      home: Home(),
    );
  }
}

