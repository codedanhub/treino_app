import 'package:flutter_test/flutter_test.dart';

import 'package:treino_app/models/treino.dart';
import 'package:treino_app/screens/formulario_treino_screen.dart';
import 'package:treino_app/services/filtro_treinos.dart';
import 'package:treino_app/widgets/campo_numerico.dart';

void main() {
  group('CampoNumerico.validar', () {
    test('séries: inteiro entre 1 e 10', () {
      String? series(String t) =>
          CampoNumerico.validar(t, minimo: 1, maximo: 10);

      expect(series(''), 'Campo obrigatório');
      expect(series('0'), 'Entre 1 e 10');
      expect(series('11'), 'Entre 1 e 10');
      expect(series('2.5'), 'Use um número inteiro');
      expect(series('1'), isNull);
      expect(series('10'), isNull);
    });

    test('repetições: inteiro entre 1 e 100', () {
      String? reps(String t) =>
          CampoNumerico.validar(t, minimo: 1, maximo: 100);

      expect(reps('101'), 'Entre 1 e 100');
      expect(reps('100'), isNull);
    });

    test('carga: opcional, mas não pode ser negativa', () {
      String? carga(String t) =>
          CampoNumerico.validar(t, obrigatorio: false, decimal: true);

      expect(carga(''), isNull); // vazio é permitido
      expect(carga('-5'), 'Mínimo 0');
      expect(carga('42,5'), isNull); // vírgula também vale
      expect(carga('abc'), 'Número inválido');
    });
  });

  test('validarNome exige pelo menos 3 caracteres', () {
    expect(validarNome(''), 'Campo obrigatório');
    expect(validarNome('  '), 'Campo obrigatório');
    expect(validarNome('AB'), 'Use pelo menos 3 caracteres');
    expect(validarNome('Treino A'), isNull);
  });

  group('filtrarTreinos', () {
    const treinos = [
      Treino(id: '1', nome: 'Treino C', diaSemana: 5, grupoMuscular: 'Pernas'),
      Treino(id: '2', nome: 'Treino B', diaSemana: 1, grupoMuscular: 'Costas'),
      Treino(
        id: '3',
        nome: 'Treino A',
        diaSemana: 1,
        grupoMuscular: 'Peito e tríceps',
      ),
    ];

    test('sem filtro, ordena por dia e depois por nome', () {
      final nomes = filtrarTreinos(treinos).map((t) => t.nome).toList();
      expect(nomes, ['Treino A', 'Treino B', 'Treino C']);
    });

    test('busca no grupo muscular ignorando acento e maiúsculas', () {
      final r = filtrarTreinos(treinos, busca: 'TRICEPS');
      expect(r.map((t) => t.id), ['3']);
    });

    test('filtro por dia da semana', () {
      final r = filtrarTreinos(treinos, diaSemana: 5);
      expect(r.map((t) => t.id), ['1']);
    });

    test('busca e dia juntos podem não encontrar nada', () {
      expect(filtrarTreinos(treinos, busca: 'pernas', diaSemana: 1), isEmpty);
    });
  });
}
