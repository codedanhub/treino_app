import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:treino_app/models/treino.dart';
import 'package:treino_app/services/treino_storage_service.dart';

void main() {
  group('Modelos com dados faltando', () {
    test('campos faltando recebem valor padrão', () {
      final treino = Treino.fromMap({
        'id': 't1',
        'diaSemana': 9, // fora de 1..7
        'exercicios': [
          {'id': 'e1', 'nome': 'Supino', 'series': 4.0}, // sem repetições
          {'nome': 'Sem id'}, // inválido: deve ser pulado
          'texto qualquer', // nem é um Map: também pulado
        ],
      });

      expect(treino.nome, 'Sem nome');
      expect(treino.grupoMuscular, 'Não informado');
      expect(treino.diaSemana, 1);
      expect(treino.nomeDiaSemana, 'Segunda'); // não quebra
      expect(treino.exercicios.length, 1);
      expect(treino.exercicios.single.series, 4);
      expect(treino.exercicios.single.repeticoes, 1);
    });

    test('treino sem id é recusado', () {
      expect(
        () => Treino.fromMap({'nome': 'Treino A'}),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Armazenamento com dados estragados', () {
    final servico = TreinoStorageService();

    test('item estragado é pulado e os outros carregam', () async {
      SharedPreferences.setMockInitialValues({
        'treinos': jsonEncode([
          {'id': '1', 'nome': 'Treino A', 'diaSemana': 1},
          {'nome': 'sem id'},
          42,
        ]),
      });
      final treinos = await servico.carregarTreinos();
      expect(treinos.map((t) => t.nome), ['Treino A']);
    });

    test('texto vazio é tratado como nenhum treino', () async {
      SharedPreferences.setMockInitialValues({'treinos': ''});
      expect(await servico.carregarTreinos(), isEmpty);
    });

    test('JSON corrompido gera StorageException com mensagem clara', () async {
      SharedPreferences.setMockInitialValues({'treinos': '[{"id": "1",'});
      expect(
        servico.carregarTreinos(),
        throwsA(
          isA<StorageException>().having(
            (e) => e.mensagem,
            'mensagem',
            contains('corrompidos'),
          ),
        ),
      );
    });

    test('sessão com data inválida é pulada', () async {
      SharedPreferences.setMockInitialValues({
        'sessoes': jsonEncode([
          {'id': 's1', 'treinoId': '1', 'data': '2026-12-01T10:00:00.000'},
          {'id': 's2', 'treinoId': '1', 'data': 'ontem'},
        ]),
      });
      final sessoes = await servico.carregarSessoes();
      expect(sessoes.map((s) => s.id), ['s1']);
    });
  });
}
