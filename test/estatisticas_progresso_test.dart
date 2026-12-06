import 'package:flutter_test/flutter_test.dart';

import 'package:treino_app/models/sessao_treino.dart';
import 'package:treino_app/services/datas.dart';
import 'package:treino_app/services/estatisticas.dart';
import 'package:treino_app/services/grupos_musculares.dart';
import 'package:treino_app/services/textos.dart';

SessaoTreino sessao(String id, DateTime data, {String treinoId = 't1'}) =>
    SessaoTreino(id: id, treinoId: treinoId, data: data);

/// "Hoje" fixo nos testes: domingo, 06/12/2026, à noite. A semana atual
/// começou na segunda 30/11.
final hoje = DateTime(2026, 12, 6, 20);

void main() {
  group('Resumo da semana e sequência', () {
    test('treinosNaSemana conta só a semana de hoje', () {
      final sessoes = [
        sessao('a', DateTime(2026, 11, 30, 7)), // segunda desta semana
        sessao('b', DateTime(2026, 12, 6, 9)), // domingo desta semana
        sessao('c', DateTime(2026, 11, 29)), // domingo passado
      ];
      expect(treinosNaSemana(sessoes, hoje: hoje), 2);
      expect(treinosNaSemana([], hoje: hoje), 0);
    });

    test('melhorSemana acha a semana com mais treinos', () {
      final sessoes = [
        sessao('a', DateTime(2026, 11, 2)),
        sessao('b', DateTime(2026, 11, 3)),
        sessao('c', DateTime(2026, 11, 4)),
        sessao('d', DateTime(2026, 12, 1)),
      ];
      expect(melhorSemana(sessoes), 3);
      expect(melhorSemana([]), 0);
    });

    test('sequenciaDeSemanas conta semanas seguidas até a atual', () {
      final sessoes = [
        sessao('a', DateTime(2026, 12, 2)), // esta semana
        sessao('b', DateTime(2026, 11, 25)), // semana passada
        sessao('c', DateTime(2026, 11, 17)), // retrasada
        // semana de 09/11 sem treino: a sequência para aqui
        sessao('d', DateTime(2026, 11, 3)),
      ];
      expect(sequenciaDeSemanas(sessoes, hoje: hoje), 3);
    });

    test('semana atual ainda sem treino não quebra a sequência', () {
      final sessoes = [
        sessao('a', DateTime(2026, 11, 25)), // semana passada
        sessao('b', DateTime(2026, 11, 18)), // retrasada
      ];
      expect(sequenciaDeSemanas(sessoes, hoje: hoje), 2);
    });

    test('sem treino nesta nem na semana passada, a sequência é zero', () {
      final sessoes = [sessao('a', DateTime(2026, 11, 10))];
      expect(sequenciaDeSemanas(sessoes, hoje: hoje), 0);
      expect(sequenciaDeSemanas([], hoje: hoje), 0);
    });
  });

  group('Calendário de constância', () {
    test('tem as colunas pedidas, com 7 dias cada', () {
      final grade = gradeDoCalendario([], semanas: 12, hoje: hoje);
      expect(grade.length, 12);
      expect(grade.every((coluna) => coluna.length == 7), isTrue);
    });

    test('conta os treinos de cada dia no lugar certo', () {
      final sessoes = [
        sessao('a', DateTime(2026, 12, 2, 7)), // quarta desta semana
        sessao('b', DateTime(2026, 12, 2, 19)), // mesmo dia, outro horário
        sessao('c', DateTime(2026, 11, 23)), // segunda da semana passada
      ];
      final grade = gradeDoCalendario(sessoes, semanas: 4, hoje: hoje);

      // Última coluna = semana atual; índice 2 = quarta-feira.
      expect(grade[3][2], 2);
      // Penúltima coluna = semana passada; índice 0 = segunda.
      expect(grade[2][0], 1);
      // Um dia qualquer sem treino vale 0.
      expect(grade[0][0], 0);
    });

    test('dias que ainda não chegaram ficam null', () {
      // Quarta-feira: quinta, sexta, sábado e domingo ainda não chegaram.
      final quarta = DateTime(2026, 12, 2, 12);
      final semanaAtual = gradeDoCalendario([], semanas: 2, hoje: quarta).last;
      expect(semanaAtual, [0, 0, 0, null, null, null, null]);
    });
  });

  group('Grupos musculares', () {
    test('categoriaDoGrupo reconhece o grupo, sem ligar para acentos', () {
      expect(categoriaDoGrupo('Peito'), 'Peito');
      expect(categoriaDoGrupo('COSTAS e bíceps'), 'Costas');
      expect(categoriaDoGrupo('Glúteos'), 'Pernas');
      expect(categoriaDoGrupo('Abdômen'), 'Abdômen');
      expect(categoriaDoGrupo('Tríceps'), 'Braços');
      expect(categoriaDoGrupo('Yoga'), 'Outros');
      expect(categoriaDoGrupo(''), 'Outros');
    });

    test('quando cita dois grupos, vale o que vem primeiro', () {
      expect(categoriaDoGrupo('Peito e tríceps'), 'Peito');
      expect(categoriaDoGrupo('Tríceps e peito'), 'Braços');
    });

    test('distribuicaoPorGrupo conta e ordena do mais treinado', () {
      final grupos = {'t1': 'Peito', 't2': 'Pernas', 't3': 'Costas'};
      final sessoes = [
        sessao('a', hoje, treinoId: 't2'),
        sessao('b', hoje, treinoId: 't1'),
        sessao('c', hoje, treinoId: 't2'),
        sessao('d', hoje, treinoId: 't2'),
        sessao('e', hoje, treinoId: 't1'),
        sessao('f', hoje, treinoId: 't3'),
        // treino apagado: não há grupo, então conta como "Outros"
        sessao('g', hoje, treinoId: 'apagado'),
      ];

      final distribuicao = distribuicaoPorGrupo(sessoes, grupos);
      expect(distribuicao.keys.toList(), [
        'Pernas',
        'Peito',
        'Costas',
        'Outros',
      ]);
      expect(distribuicao['Pernas'], 3);
      expect(distribuicao['Peito'], 2);
      expect(distribuicao.values.fold(0, (a, b) => a + b), sessoes.length);
    });
  });

  group('Datas', () {
    test('dataPorExtenso escreve em português', () {
      expect(dataPorExtenso(DateTime(2026, 12, 6)), 'Domingo, 6 de dezembro');
      expect(dataPorExtenso(DateTime(2026, 3, 2)), 'Segunda, 2 de março');
    });

    test('saudacao muda conforme a hora', () {
      expect(saudacao(DateTime(2026, 12, 6, 8)), 'Bom dia');
      expect(saudacao(DateTime(2026, 12, 6, 14)), 'Boa tarde');
      expect(saudacao(DateTime(2026, 12, 6, 21)), 'Boa noite');
      expect(saudacao(DateTime(2026, 12, 6, 2)), 'Boa noite');
    });

    test('diaMes usa dois dígitos', () {
      expect(diaMes(DateTime(2026, 3, 2)), '02/03');
      expect(diaMes(DateTime(2026, 12, 25)), '25/12');
    });

    test('contar escolhe singular ou plural', () {
      expect(contar(1, 'treino', 'treinos'), '1 treino');
      expect(contar(0, 'treino', 'treinos'), '0 treinos');
      expect(contar(3, 'exercício', 'exercícios'), '3 exercícios');
    });
  });
}
