import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/estatisticas.dart';
import '../../tema.dart';

/// Gráfico de barras (fl_chart) com os treinos de cada semana.
///
/// - As barras têm o degradê laranja → limão e um "trilho" escuro atrás.
/// - Ao abrir, as barras crescem do zero (animação).
/// - Tocar numa barra mostra um balão (tooltip) e avisa a tela pelo
///   callback [aoSelecionar], que então lista os treinos daquela semana.
class GraficoSemanas extends StatefulWidget {
  final List<ResumoSemana> semanas;
  final int? selecionada;
  final ValueChanged<int> aoSelecionar;

  const GraficoSemanas({
    super.key,
    required this.semanas,
    required this.selecionada,
    required this.aoSelecionar,
  });

  @override
  State<GraficoSemanas> createState() => _GraficoSemanasState();
}

class _GraficoSemanasState extends State<GraficoSemanas> {
  /// Começa false (barras com altura zero) e vira true logo depois do
  /// primeiro desenho. O fl_chart anima a mudança de altura sozinho, e é
  /// isso que faz as barras "crescerem" quando a tela abre.
  bool _mostrar = false;

  static final _formatoDia = DateFormat('dd/MM');

  @override
  void initState() {
    super.initState();
    // addPostFrameCallback roda depois que o primeiro quadro foi desenhado.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _mostrar = true);
    });
  }

  String _textoTreinos(int total) => total == 1 ? '1 treino' : '$total treinos';

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final semanas = widget.semanas;
    final maior = maiorTotal(semanas);

    // Teto do eixo Y um pouco acima da maior barra, para o balão caber.
    final maxY = (maior < 4 ? 4 : maior + 1).toDouble();

    return BarChart(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        // Cada semana vira um grupo com uma barra (rod).
        // x é a posição (índice) e toY é a altura (quantidade de treinos).
        barGroups: [
          for (var i = 0; i < semanas.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: _mostrar ? semanas[i].total.toDouble() : 0,
                  width: 18,
                  borderRadius: BorderRadius.circular(6),
                  // Com uma semana escolhida, as outras ficam apagadas.
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors:
                        (widget.selecionada == null || widget.selecionada == i)
                        ? const [CoresApp.laranja, CoresApp.limao]
                        : [
                            CoresApp.laranja.withValues(alpha: 0.35),
                            CoresApp.limao.withValues(alpha: 0.35),
                          ],
                  ),
                  // O "trilho": uma barra de fundo até o topo do gráfico.
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY,
                    color: cores.surfaceContainerHigh,
                  ),
                ),
              ],
            ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              // Embaixo de cada barra, a data da segunda-feira da semana.
              getTitlesWidget: (valor, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  DateFormat('d/M').format(semanas[valor.toInt()].inicio),
                  style: TextStyle(fontSize: 11, color: cores.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ),
        barTouchData: BarTouchData(
          // Tooltip: o balão que aparece ao tocar na barra.
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => Colors.white,
            tooltipBorderRadius: BorderRadius.circular(12),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            maxContentWidth: 160,
            getTooltipItem: (grupo, indiceGrupo, barra, indiceBarra) {
              final semana = semanas[grupo.x];
              return BarTooltipItem(
                '${_textoTreinos(semana.total)}\n',
                const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(
                    text:
                        '${_formatoDia.format(semana.inicio)} a '
                        '${_formatoDia.format(semana.fim)}',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            },
          ),
          // touchCallback é chamado a cada toque. Quando o dedo solta em
          // cima de uma barra (FlTapUpEvent num toque rápido, FlLongPressEnd
          // depois de segurar), avisamos a tela qual semana foi escolhida.
          touchCallback: (evento, resposta) {
            if (evento is! FlTapUpEvent && evento is! FlLongPressEnd) return;
            final indice = resposta?.spot?.touchedBarGroupIndex;
            if (indice != null) widget.aoSelecionar(indice);
          },
        ),
      ),
    );
  }
}
