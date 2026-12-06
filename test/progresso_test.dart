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

    expect(find.byType(BarChart), findsOneWidget);
    expect(
      find.textContaining('3 treinos nas últimas 8 semanas'),
      findsOneWidget,
    );
    expect(
      find.text('Toque em uma barra para ver os treinos da semana.'),
      findsOneWidget,
    );

    // Toca na última barra (semana atual): fica no último oitavo da área
    // do gráfico, logo acima dos rótulos de baixo.
    final area = tester.getRect(find.byType(BarChart));
    const reservadoEsquerda = 28.0;
    final larguraUtil = area.width - reservadoEsquerda;
    final x = area.left + reservadoEsquerda + larguraUtil * (7.5 / 8);
    final y = area.bottom - 28 - 20;
    await tester.tapAt(Offset(x, y));
    await tester.pumpAndSettle();

    expect(find.textContaining('Semana de'), findsOneWidget);
    expect(find.text('Treino A'), findsNWidgets(3));
  });
}
