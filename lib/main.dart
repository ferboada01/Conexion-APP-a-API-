import 'package:flutter/material.dart';
import 'package:primer_proyecto_movile_apps/config/theme/app_theme.dart';
//import 'package:primer_proyecto_movile_apps/presentacion/chat/chat_screen.dart';
import 'package:primer_proyecto_movile_apps/presentacion/chat/login.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material App',
      debugShowCheckedModeBanner: false,
      // theme: es la "ropa" de la app (colores). Viene de AppTheme.
      theme: AppTheme(selectedColor: 0).theme(),
      // home: es la primera PANTALLA. Tiene que ser un Widget.
      //home: const ChatScreen(),
      home: const LoginScreen(),
    );
  }
}
