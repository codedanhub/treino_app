import 'package:material_ui/material_ui.dart';

import 'screens/lista_treinos_screen.dart';
import 'tema.dart';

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
      // O tema inteiro fica em tema.dart; aqui só o aplicamos.
      theme: criarTema(),
      home: const ListaTreinosScreen(),
    );
  }
}
