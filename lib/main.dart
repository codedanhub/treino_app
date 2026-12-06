import 'package:material_ui/material_ui.dart';

import 'screens/lista_treinos_screen.dart';

void main() {
  runApp(const TreinoApp());
}

/// Raiz do app: define o tema e a tela inicial.
class TreinoApp extends StatelessWidget {
  const TreinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meus Treinos',
      debugShowCheckedModeBanner: false,
      // Um único tema aqui garante as mesmas cores em todas as telas:
      // todos os widgets pegam as cores com Theme.of(context).
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const ListaTreinosScreen(),
    );
  }
}
