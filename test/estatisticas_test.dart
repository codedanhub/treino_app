import 'package:flutter_test/flutter_test.dart';

import 'package:treino_app/models/sessao_treino.dart';
import 'package:treino_app/services/estatisticas.dart';

SessaoTreino sessao(String id, DateTime data) =>
    SessaoTreino(id: id, treinoId: 't1', data: data);

void main() {
  test('inicioDaSemana volta para a segunda, inclusive virando o mês', () {
    // 02/12/2026 é quarta-feira; a segunda daquela semana é 30/11.
    expect(
      inicioDaSemana(DateTime(2026, 12, 2, 18, 30)),
      DateTime(2026, 11, 30),
    );
    // Segunda continua na própria segunda (à meia-noite).
    expect(inicioDaSemana(DateTime(2026, 11, 30, 7)), DateTime(2026, 11, 30));
    // Domingo pertence à semana que começou 6 dias antes.
    expect(inicioDaSemana(DateTime(2026, 12, 6)), DateTime(2026, 11, 30));
  });

  group('sessoesPorSemana', () {
    // "Hoje" fixo: domingo 06/12/2026. Semana atual = 30/11 a 06/12.
    final hoje = DateTime(2026, 12, 6, 20);

    test('devolve sempre a quantidade pedida, da mais antiga à atual', () {
      final semanas = sessoesPorSemana([], quantidade: 8, hoje: hoje);
      expect(semanas.length, 8);
      expect(semanas.first.inicio, DateTime(2026, 10, 12));
      expect(semanas.last.inicio, DateTime(2026, 11, 30));
      expect(semanas.last.fim, DateTime(2026, 12, 6));
      expect(semanas.every((s) => s.total == 0), isTrue);
    });

    test('coloca cada sessão na semana certa', () {
      final semanas = sessoesPorSemana(
        [
          sessao('a', DateTime(2026, 12, 1, 8)), // semana atual
          sessao('b', DateTime(2026, 12, 6, 23, 59)), // domingo: atual
          sessao('c', DateTime(2026, 11, 29, 23, 59)), // domingo anterior
          sessao('d', DateTime(2026, 11, 23)), // segunda, 1 semana antes
          sessao('e', DateTime(2026, 1, 1)), // antiga demais: fica de fora
        ],
        quantidade: 8,
        hoje: hoje,
      );

      expect(semanas.last.sessoes.map((s) => s.id), ['a', 'b']);
      expect(semanas[6].sessoes.map((s) => s.id), ['d', 'c']); // em ordem
      // Só 4 sessões entram nas 8 semanas: a "e" é antiga demais.
      expect(semanas.fold(0, (soma, s) => soma + s.total), 4);
      expect(maiorTotal(semanas), 2);
    });
  });
}
