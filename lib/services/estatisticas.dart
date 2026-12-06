import '../models/sessao_treino.dart';
import 'grupos_musculares.dart';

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

// ------------------------------------------------------- Histórico todo

/// Quantos treinos em cada semana de todo o histórico.
/// A chave do Map é a segunda-feira da semana.
///
/// O fold começa com um Map vazio e, para cada sessão, soma 1 na semana
/// dela: no fim, o Map tem a contagem de todas as semanas.
Map<DateTime, int> contagemPorSemana(List<SessaoTreino> sessoes) {
  return sessoes.fold(<DateTime, int>{}, (mapa, sessao) {
    final semana = inicioDaSemana(sessao.data);
    mapa[semana] = (mapa[semana] ?? 0) + 1;
    return mapa;
  });
}

/// Treinos feitos na semana de [hoje] (padrão: agora).
int treinosNaSemana(List<SessaoTreino> sessoes, {DateTime? hoje}) =>
    contagemPorSemana(sessoes)[inicioDaSemana(hoje ?? DateTime.now())] ?? 0;

/// Maior quantidade de treinos já feita em uma única semana.
int melhorSemana(List<SessaoTreino> sessoes) =>
    contagemPorSemana(sessoes).values
        .fold(0, (maior, total) => total > maior ? total : maior);

/// Sequência atual: quantas semanas seguidas, até agora, tiveram pelo
/// menos um treino.
///
/// A semana atual ainda está em andamento: se nela ainda não houve treino,
/// ela não quebra a sequência, e a contagem começa pela semana passada.
int sequenciaDeSemanas(List<SessaoTreino> sessoes, {DateTime? hoje}) {
  final porSemana = contagemPorSemana(sessoes);
  var semana = inicioDaSemana(hoje ?? DateTime.now());
  if ((porSemana[semana] ?? 0) == 0) {
    semana = DateTime(semana.year, semana.month, semana.day - 7);
  }

  var sequencia = 0;
  while ((porSemana[semana] ?? 0) > 0) {
    sequencia++;
    semana = DateTime(semana.year, semana.month, semana.day - 7);
  }
  return sequencia;
}

// ------------------------------------------------- Calendário (heatmap)

/// Quantos treinos em cada dia (chave = o dia, à meia-noite).
Map<DateTime, int> contagemPorDia(List<SessaoTreino> sessoes) {
  return sessoes.fold(<DateTime, int>{}, (mapa, sessao) {
    final dia = DateTime(sessao.data.year, sessao.data.month, sessao.data.day);
    mapa[dia] = (mapa[dia] ?? 0) + 1;
    return mapa;
  });
}

/// Grade do calendário de constância (o "mapa de calor").
///
/// São [semanas] colunas, da mais antiga para a atual, e cada coluna tem 7
/// valores (segunda a domingo) com a quantidade de treinos do dia. Dias que
/// ainda não chegaram ficam null, para a tela desenhá-los vazios.
List<List<int?>> gradeDoCalendario(
  List<SessaoTreino> sessoes, {
  int semanas = 12,
  DateTime? hoje,
}) {
  final agora = hoje ?? DateTime.now();
  final diaDeHoje = DateTime(agora.year, agora.month, agora.day);
  final semanaAtual = inicioDaSemana(agora);
  final porDia = contagemPorDia(sessoes);

  return List.generate(semanas, (coluna) {
    final inicio = DateTime(
      semanaAtual.year,
      semanaAtual.month,
      semanaAtual.day - 7 * (semanas - 1 - coluna),
    );
    return List.generate(7, (d) {
      final dia = DateTime(inicio.year, inicio.month, inicio.day + d);
      return dia.isAfter(diaDeHoje) ? null : (porDia[dia] ?? 0);
    });
  });
}

// ---------------------------------------------------- Grupos musculares

/// Quantos treinos de cada categoria de grupo muscular (Peito, Costas...).
///
/// [grupoPorTreino] liga o id do treino ao texto do grupo dele. O map
/// troca cada sessão pela categoria, o fold conta, e no fim ordenamos da
/// categoria mais treinada para a menos treinada.
Map<String, int> distribuicaoPorGrupo(
  List<SessaoTreino> sessoes,
  Map<String, String> grupoPorTreino,
) {
  final contagem = sessoes
      .map((s) => categoriaDoGrupo(grupoPorTreino[s.treinoId] ?? ''))
      .fold(<String, int>{}, (mapa, categoria) {
        mapa[categoria] = (mapa[categoria] ?? 0) + 1;
        return mapa;
      });

  final ordenado = contagem.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(ordenado);
}
