import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../estilo_grupo.dart';

/// Gráfico de rosca (PieChart do fl_chart) com os grupos musculares mais
/// treinados. Cada fatia tem a cor do grupo (a mesma dos cartões).
///
/// Tocar numa fatia (ou num item da legenda) destaca ela, deixando-a mais
/// grossa, e o centro da rosca mostra o nome, a quantidade e a porcentagem.
class GraficoGrupos extends StatefulWidget {
  /// Categoria -> quantidade de treinos, já ordenado (maior primeiro).
  final Map<String, int> distribuicao;

  const GraficoGrupos({super.key, required this.distribuicao});

  @override
  State<GraficoGrupos> createState() => _GraficoGruposState();
}

class _GraficoGruposState extends State<GraficoGrupos> {
  /// Índice da fatia destacada, ou null para mostrar o total no centro.
  int? _tocada;

  void _alternar(int indice) {
    // Tocar de novo na mesma fatia tira o destaque.
    setState(() => _tocada = _tocada == indice ? null : indice);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final itens = widget.distribuicao.entries.toList();
    final total = itens.fold(0, (soma, item) => soma + item.value);

    String porcentagem(int valor) => '${(valor * 100 / total).round()}%';

    final tocada = _tocada;
    final destaque = tocada == null ? null : itens[tocada];

    return Column(
      children: [
        SizedBox(
          height: 220,
          // Stack põe o texto do centro por cima do gráfico.
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                duration: const Duration(milliseconds: 300),
                PieChartData(
                  centerSpaceRadius: 64,
                  sectionsSpace: 3,
                  startDegreeOffset: -90, // começa no topo
                  sections: [
                    for (var i = 0; i < itens.length; i++)
                      PieChartSectionData(
                        value: itens[i].value.toDouble(),
                        color: EstiloGrupo.daCategoria(itens[i].key).cor
                            .withValues(
                              alpha: tocada == null || tocada == i ? 1 : 0.35,
                            ),
                        // A fatia tocada fica mais grossa.
                        radius: tocada == i ? 40 : 30,
                        showTitle: false,
                      ),
                  ],
                  pieTouchData: PieTouchData(
                    // Ao soltar o dedo numa fatia, destaca; fora das fatias
                    // (índice -1) não faz nada.
                    touchCallback: (evento, resposta) {
                      if (evento is! FlTapUpEvent) return;
                      final indice =
                          resposta?.touchedSection?.touchedSectionIndex ?? -1;
                      if (indice >= 0) _alternar(indice);
                    },
                  ),
                ),
              ),
              // Centro da rosca.
              IgnorePointer(
                child: destaque == null
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: tema.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            total == 1 ? 'treino' : 'treinos',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            EstiloGrupo.daCategoria(destaque.key).icone,
                            color: EstiloGrupo.daCategoria(destaque.key).cor,
                          ),
                          Text(
                            destaque.key,
                            style: tema.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${destaque.value} · ${porcentagem(destaque.value)}',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Legenda: também dá para tocar nela para destacar a fatia.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < itens.length; i++)
              _ItemLegenda(
                categoria: itens[i].key,
                texto: '${itens[i].key} · ${porcentagem(itens[i].value)}',
                selecionado: tocada == i,
                aoTocar: () => _alternar(i),
              ),
          ],
        ),
      ],
    );
  }
}

class _ItemLegenda extends StatelessWidget {
  final String categoria;
  final String texto;
  final bool selecionado;
  final VoidCallback aoTocar;

  const _ItemLegenda({
    required this.categoria,
    required this.texto,
    required this.selecionado,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = EstiloGrupo.daCategoria(categoria).cor;

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selecionado
              ? cor.withValues(alpha: 0.2)
              : tema.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selecionado ? cor : Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              texto,
              style: tema.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
