import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:treino_app/main.dart';
import 'package:treino_app/models/sessao_treino.dart';
import 'package:treino_app/models/treino.dart';

Future<void> abrirProgresso(WidgetTester tester) async {
  await tester.pumpWidget(const TreinoApp());
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Meu progresso'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Sem sessões, mostra o convite para registrar um treino', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await abrirProgresso(tester);

    expect(find.text('Meu progresso'), findsOneWidget);
    expect(
      find.text('Registre um treino para ver seu progresso'),
      findsOneWidget,
    );
    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('Com sessões, mostra o gráfico e a semana da barra tocada', (
    tester,
  ) async {
    // Tela mais alta, para o gráfico e a lista caberem sem rolar.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final agora = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'treinos': jsonEncode([
        const Treino(
          id: 't1',
          nome: 'Treino A',
          diaSemana: 1,
          grupoMuscular: 'Peito',
        ).toMap(),
      ]),
      // Três sessões nesta semana: a última barra fica com altura 3.
      'sessoes': jsonEncode([
        for (var i = 0; i < 3; i++)
          SessaoTreino(id: 's$i', treinoId: 't1', data: agora).toMap(),
      ]),
    });
    await abrirProgresso(tester);

    // Os três números do topo.
    expect(find.text('treinos no total'), findsOneWidget);
    expect(find.text('semanas seguidas'), findsNothing);
    expect(find.text('semana seguida'), findsOneWidget);
    expect(find.text('na melhor semana'), findsOneWidget);

    // As três seções.
    expect(find.text('Constância'), findsOneWidget);
    expect(find.text('Treinos por semana'), findsOneWidget);

    // Rola até o gráfico de barras e toca na última barra (semana atual).
    // Com 8 barras distribuídas por igual, o centro da última fica a 7,5/8
    // da largura; a altura é um pouco acima dos rótulos de baixo (28).
    await tester.ensureVisible(find.byType(BarChart));
    await tester.pumpAndSettle();
    expect(
      find.text('Toque em uma barra para ver os treinos da semana.'),
      findsOneWidget,
    );
    final area = tester.getRect(find.byType(BarChart));
    final x = area.left + area.width * (7.5 / 8);
    final y = area.bottom - 28 - 20;
    await tester.tapAt(Offset(x, y));
    await tester.pumpAndSettle();

    expect(find.textContaining('Semana de'), findsOneWidget);
    expect(find.text('Treino A'), findsNWidgets(3));

    // Rosca dos grupos: o único grupo é Peito (100%). Tocar na legenda
    // destaca a fatia e mostra o nome no centro da rosca.
    await tester.scrollUntilVisible(find.text('Peito · 100%'), 200);
    await tester.pumpAndSettle();
    expect(find.byType(PieChart), findsOneWidget);
    expect(find.text('Peito'), findsNothing);
    await tester.tap(find.text('Peito · 100%'));
    await tester.pumpAndSettle();
    expect(find.text('Peito'), findsOneWidget);
    expect(find.text('3 · 100%'), findsOneWidget);
  });
}
