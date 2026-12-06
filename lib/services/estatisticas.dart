import '../models/sessao_treino.dart';

/// Resumo de uma semana (segunda a domingo) para o gráfico de progresso.
class ResumoSemana {
  /// Segunda-feira à meia-noite.
  final DateTime inicio;

  /// Domingo (último dia da semana). Usado só para mostrar o intervalo.
  final DateTime fim;

  /// Sessões registradas nessa semana, da mais antiga para a mais nova.
  final List<SessaoTreino> sessoes;

  const ResumoSemana({
    required this.inicio,
    required this.fim,
    required this.sessoes,
  });

  /// Quantos treinos foram feitos na semana: é a altura da barra.
  int get total => sessoes.length;
}

/// Segunda-feira da semana de [data], à meia-noite.
///
/// Usamos o construtor DateTime(ano, mês, dia - x) em vez de subtract(),
/// porque ele acerta sozinho a virada de mês/ano (dia 0 vira o último dia
/// do mês anterior) e não sofre com horário de verão.
DateTime inicioDaSemana(DateTime data) {
  return DateTime(data.year, data.month, data.day - (data.weekday - 1));
}

/// Agrupa as [sessoes] nas últimas [quantidade] semanas, incluindo a atual.
///
/// Devolve sempre [quantidade] itens, da semana mais antiga para a atual,
/// inclusive semanas sem nenhum treino (barra zerada). Sessões mais antigas
/// que esse período ficam de fora. [hoje] existe para os testes poderem
/// fixar a data; no app fica o padrão (agora).
List<ResumoSemana> sessoesPorSemana(
  List<SessaoTreino> sessoes, {
  int quantidade = 8,
  DateTime? hoje,
}) {
  final semanaAtual = inicioDaSemana(hoje ?? DateTime.now());

  // List.generate cria os inícios de semana: i = 0 é a mais antiga.
  final inicios = List.generate(
    quantidade,
    (i) => DateTime(
      semanaAtual.year,
      semanaAtual.month,
      semanaAtual.day - 7 * (quantidade - 1 - i),
    ),
  );

  // map: cada início de semana vira um ResumoSemana com as sessões
  // filtradas (where) pelo intervalo [inicio, proximaSegunda).
  return inicios.map((inicio) {
    final proximaSegunda = DateTime(inicio.year, inicio.month, inicio.day + 7);
    final daSemana =
        sessoes
            .where(
              (s) =>
                  !s.data.isBefore(inicio) && s.data.isBefore(proximaSegunda),
            )
            .toList()
          ..sort((a, b) => a.data.compareTo(b.data));

    return ResumoSemana(
      inicio: inicio,
      fim: DateTime(inicio.year, inicio.month, inicio.day + 6),
      sessoes: daSemana,
    );
  }).toList();
}

/// Soma dos treinos de todas as semanas. O fold percorre a lista levando
/// um acumulador: começa em 0 e soma o total de cada semana.
int totalDeTreinos(List<ResumoSemana> semanas) =>
    semanas.fold(0, (soma, semana) => soma + semana.total);

/// Maior total entre as semanas (define a altura máxima do gráfico).
/// Também com fold, guardando o maior valor visto até agora.
int maiorTotal(List<ResumoSemana> semanas) => semanas.fold(
  0,
  (maior, semana) => semana.total > maior ? semana.total : maior,
);
