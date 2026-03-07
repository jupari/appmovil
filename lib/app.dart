import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/tarea_provider.dart';
import 'providers/linea_provider.dart';
import 'providers/trabajador_provider.dart';
import 'screens/inicio_screen.dart';
import 'utils/constantes.dart';

class AppMovil extends StatelessWidget {
  const AppMovil({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TareaProvider()),
        ChangeNotifierProvider(create: (_) => LineaProvider()),
        ChangeNotifierProvider(create: (_) => TrabajadorProvider()),
      ],
      child: MaterialApp(
        title: AppTextos.appNombre,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColores.primario,
            primary: AppColores.primario,
            secondary: AppColores.secundario,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
            scrolledUnderElevation: 1,
          ),
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        home: const InicioScreen(),
      ),
    );
  }
}
