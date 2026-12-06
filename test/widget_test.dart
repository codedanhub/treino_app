import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:treino_app/main.dart';
import 'package:treino_app/models/treino.dart';
import 'package:treino_app/widgets/treino_card.dart';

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

  testWidgets('Salvar formulário vazio mostra os erros e não sai da tela', (
    tester,
  ) async {
    await tester.pumpWidget(const TreinoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar treino'));
    await tester.pumpAndSettle();

    expect(find.text('Campo obrigatório'), findsWidgets);
    expect(find.text('Escolha o dia da semana'), findsOneWidget);
    expect(find.text('Adicione pelo menos 1 exercício'), findsOneWidget);
    expect(find.text('Novo treino'), findsOneWidget); // continua no formulário
  });

  testWidgets('Criar um treino completo pelo formulário e vê-lo na lista', (
    tester,
  ) async {
    await tester.pumpWidget(const TreinoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome do treino'),
      'Treino A',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Grupo muscular'),
      'Peito',
    );

    // Escolhe o dia no dropdown. O ".last" pega o item do menu aberto.
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Segunda').last);
    await tester.pumpAndSettle();

    // Adiciona um exercício pelo diálogo (séries e repetições já vêm 3 e 10).
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome'),
      'Supino reto',
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar treino'));
    await tester.pumpAndSettle();

    // Voltou para a lista, que recarregou sem reiniciar o app.
    expect(find.text('Treino A'), findsOneWidget);
    expect(find.text('Nenhum treino cadastrado'), findsNothing);
    // E avisou o sucesso com um SnackBar.
    expect(find.text('Treino "Treino A" criado.'), findsOneWidget);
  });

  testWidgets('Excluir pede confirmação, volta à lista e avisa o sucesso', (
    tester,
  ) async {
    const treino = Treino(
      id: '1',
      nome: 'Treino A',
      diaSemana: 1,
      grupoMuscular: 'Peito',
    );
    SharedPreferences.setMockInitialValues({
      'treinos': jsonEncode([treino.toMap()]),
    });

    await tester.pumpWidget(const TreinoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Treino A'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir treino?'), findsOneWidget);

    // O botão "Excluir" do diálogo (o ícone da AppBar só tem tooltip).
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum treino cadastrado'), findsOneWidget);
    expect(find.text('Treino "Treino A" excluído.'), findsOneWidget);
  });

  testWidgets('Dados corrompidos mostram erro com botão Tentar novamente', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'treinos': 'isto não é JSON'});

    await tester.pumpWidget(const TreinoApp());
    await tester.pumpAndSettle();

    expect(find.text('Erro ao carregar os treinos'), findsOneWidget);
    expect(find.textContaining('corrompidos'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('Busca filtra a lista e mostra aviso quando nada é encontrado', (
    tester,
  ) async {
    // Tela de celular: o cabeçalho novo é alto e a lista precisa caber.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    const treinos = [
      Treino(id: '1', nome: 'Treino A', diaSemana: 1, grupoMuscular: 'Peito'),
      Treino(id: '2', nome: 'Treino B', diaSemana: 3, grupoMuscular: 'Costas'),
    ];
    SharedPreferences.setMockInitialValues({
      'treinos': jsonEncode(treinos.map((t) => t.toMap()).toList()),
    });

    await tester.pumpWidget(const TreinoApp());
    await tester.pumpAndSettle();
    expect(cartao('Treino A'), findsOneWidget);
    expect(cartao('Treino B'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'costas');
    await tester.pumpAndSettle();
    expect(cartao('Treino A'), findsNothing);
    expect(cartao('Treino B'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ombro');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum treino encontrado'), findsOneWidget);

    await tester.ensureVisible(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    expect(cartao('Treino A'), findsOneWidget);
    expect(cartao('Treino B'), findsOneWidget);
  });
}

/// Procura o nome só dentro dos cartões da lista (o cartão "Treino de hoje"
/// também pode mostrar o nome, dependendo do dia em que o teste roda).
Finder cartao(String nome) => find.widgetWithText(TreinoCard, nome);
