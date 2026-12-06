import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:treino_app/main.dart';

void main() {
  setUp(() {
    // Armazenamento falso e vazio, para o teste não depender do celular.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Tela inicial mostra o estado vazio quando não há treinos', (
    tester,
  ) async {
    await tester.pumpWidget(const TreinoApp());
    await tester.pumpAndSettle();

    expect(find.text('Meus Treinos'), findsOneWidget);
    expect(find.text('Nenhum treino cadastrado'), findsOneWidget);
  });

  testWidgets('Criar um treino pelo formulário e vê-lo na lista', (
    tester,
  ) async {
    await tester.pumpWidget(const TreinoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Novo treino'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome do treino'),
      'Treino A',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Grupo muscular'),
      'Peito',
    );
    await tester.tap(find.text('Salvar treino'));
    await tester.pumpAndSettle();

    // Voltou para a lista, que recarregou sem reiniciar o app.
    expect(find.text('Treino A'), findsOneWidget);
    expect(find.text('Nenhum treino cadastrado'), findsNothing);
  });
}
