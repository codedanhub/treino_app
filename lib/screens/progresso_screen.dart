import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/sessao_treino.dart';
import '../models/treino.dart';
import '../services/estatisticas.dart';
import '../services/treino_storage_service.dart';
import '../widgets/estado_vazio.dart';

/// Tudo o que a tela precisa, carregado de uma vez: as sessões (para as
/// barras) e os nomes dos treinos (para a lista da semana tocada).
class _DadosProgresso {
  final List<SessaoTreino> sessoes;
  final Map<String, String> nomesTreinos;

  const _DadosProgresso(this.sessoes, this.nomesTreinos);
}

/// Tela de progresso: gráfico de barras com os treinos feitos por semana.
///
/// É o recurso adicional do app. StatefulWidget porque guarda o Future dos
/// dados e qual barra o usuário tocou.
class ProgressoScreen extends StatefulWidget {
  const ProgressoScreen({super.key});

  @override
  State<ProgressoScreen> createState() => _ProgressoScreenState();
}

class _ProgressoScreenState extends State<ProgressoScreen> {
  /// Quantas semanas aparecem no gráfico (a atual e as 7 anteriores).
  static const _quantidadeSemanas = 8;

  final _storage = TreinoStorageService();
  late Future<_DadosProgresso> _futuroDados;

  /// Índice da barra tocada (0 = semana mais antiga), ou null se nenhuma.
  int? _semanaSelecionada;

  // DateFormat (pacote intl) formata datas: 'dd/MM' vira "01/12".
  static final _formatoDia = DateFormat('dd/MM');

  @override
  void initState() {
    super.initState();
    _futuroDados = _carregar();
  }

  Future<_DadosProgresso> _carregar() async {
    final sessoes = await _storage.carregarSessoes();
    final treinos = await _storage.carregarTreinos();
    // Map id -> nome, para achar o nome do treino de cada sessão.
    final nomes = {for (final t in treinos) t.id: t.nome};
    return _DadosProgresso(sessoes, nomes);
  }

  void _recarregar() {
    setState(() {
      _semanaSelecionada = null;
      _futuroDados = _carregar();
    });
  }

  String _intervalo(ResumoSemana semana) =>
      '${_formatoDia.format(semana.inicio)} a ${_formatoDia.format(semana.fim)}';

  String _textoTreinos(int total) => total == 1 ? '1 treino' : '$total treinos';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu progresso')),
      body: FutureBuilder<_DadosProgresso>(
        future: _futuroDados,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final erro = snapshot.error;
            return EstadoVazio(
              icone: Icons.error_outline,
              titulo: 'Erro ao carregar o histórico',
              mensagem: erro is StorageException
                  ? erro.mensagem
                  : 'Ocorreu um erro inesperado.',
              acao: FilledButton.icon(
                onPressed: _recarregar,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            );
          }

          final dados = snapshot.data!;
          if (dados.sessoes.isEmpty) {
            return const EstadoVazio(
              icone: Icons.bar_chart,
              titulo: 'Registre um treino para ver seu progresso',
              mensagem:
                  'Abra um treino e toque em "Registrar treino de hoje". '
                  'Cada registro vira parte de uma barra do gráfico.',
            );
          }

          final semanas = sessoesPorSemana(
            dados.sessoes,
            quantidade: _quantidadeSemanas,
          );
          return _construirConteudo(semanas, dados.nomesTreinos);
        },
      ),
    );
  }

  /// Resumo + gráfico + lista da semana tocada, tudo em um ListView
  /// para rolar em telas pequenas sem overflow.
  Widget _construirConteudo(
    List<ResumoSemana> semanas,
    Map<String, String> nomesTreinos,
  ) {
    final tema = Theme.of(context);
    final total = totalDeTreinos(semanas);
    final media = total / semanas.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Treinos por semana', style: tema.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          '${_textoTreinos(total)} nas últimas ${semanas.length} semanas · '
          'média de ${media.toStringAsFixed(1).replaceAll('.', ',')} por semana',
          style: tema.textTheme.bodyMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        // O gráfico precisa de uma altura definida dentro do ListView.
        SizedBox(height: 260, child: _construirGrafico(semanas)),
        const SizedBox(height: 16),
        const Divider(),
        _construirDetalhesSemana(semanas, nomesTreinos),
      ],
    );
  }

  Widget _construirGrafico(List<ResumoSemana> semanas) {
    final cores = Theme.of(context).colorScheme;
    final maior = maiorTotal(semanas);

    // Teto do eixo Y um pouco acima da maior barra, para o tooltip caber.
    final maxY = (maior < 4 ? 4 : maior + 1).toDouble();
    // Com muitos treinos, marca o eixo de 2 em 2 (ou mais) para não amontoar.
    final intervaloY = (maxY / 5).ceilToDouble().clamp(1, 100).toDouble();

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        // Cada semana vira um grupo com uma barra (rod).
        // x é a posição (índice) e toY é a altura (quantidade de treinos).
        barGroups: [
          for (var i = 0; i < semanas.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: semanas[i].total.toDouble(),
                  width: 22,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                  // A barra tocada fica com uma cor mais forte.
                  color: i == _semanaSelecionada
                      ? cores.tertiary
                      : cores.primary,
                ),
              ],
            ),
        ],
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: intervaloY,
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: intervaloY,
              getTitlesWidget: (valor, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  valor.toInt().toString(),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              // Embaixo de cada barra, a data da segunda-feira da semana.
              getTitlesWidget: (valor, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  DateFormat('d/M').format(semanas[valor.toInt()].inicio),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
          ),
        ),
        barTouchData: BarTouchData(
          // Tooltip: o balão que aparece ao tocar na barra.
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => cores.inverseSurface,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            maxContentWidth: 160,
            getTooltipItem: (grupo, indiceGrupo, barra, indiceBarra) {
              final semana = semanas[grupo.x];
              return BarTooltipItem(
                '${_textoTreinos(semana.total)}\n',
                TextStyle(
                  color: cores.onInverseSurface,
                  fontWeight: FontWeight.bold,
                ),
                children: [
                  TextSpan(
                    text: _intervalo(semana),
                    style: TextStyle(
                      color: cores.onInverseSurface,
                      fontWeight: FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            },
          ),
          // touchCallback é chamado a cada toque. Quando o dedo solta em
          // cima de uma barra (FlTapUpEvent num toque rápido, FlLongPressEnd
          // depois de segurar), guardamos qual foi para mostrar a lista
          // daquela semana embaixo do gráfico.
          touchCallback: (evento, resposta) {
            if (evento is! FlTapUpEvent && evento is! FlLongPressEnd) return;
            final indice = resposta?.spot?.touchedBarGroupIndex;
            if (indice != null && indice != _semanaSelecionada) {
              setState(() => _semanaSelecionada = indice);
            }
          },
        ),
      ),
    );
  }

  /// Lista os treinos feitos na semana da barra tocada.
  Widget _construirDetalhesSemana(
    List<ResumoSemana> semanas,
    Map<String, String> nomesTreinos,
  ) {
    final tema = Theme.of(context);
    final indice = _semanaSelecionada;

    if (indice == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Icon(Icons.touch_app, color: tema.colorScheme.outline),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Toque em uma barra para ver os treinos da semana.'),
            ),
          ],
        ),
      );
    }

    final semana = semanas[indice];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'Semana de ${_intervalo(semana)}',
          style: tema.textTheme.titleSmall,
        ),
        if (semana.sessoes.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Nenhum treino registrado nesta semana.'),
          )
        else
          for (final sessao in semana.sessoes)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_outline),
              // Se o treino foi apagado, o nome não existe mais no Map.
              title: Text(nomesTreinos[sessao.treinoId] ?? 'Treino removido'),
              subtitle: Text(
                '${Treino.diasDaSemana[sessao.data.weekday]}, '
                '${_formatoDia.format(sessao.data)}',
              ),
            ),
      ],
    );
  }
}
