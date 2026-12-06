import 'package:material_ui/material_ui.dart';

import '../../models/treino.dart';
import '../../tema.dart';

/// Calendário de constância (mapa de calor): cada quadradinho é um dia,
/// cada coluna é uma semana (segunda em cima, domingo embaixo). Quanto mais
/// treinos no dia, mais forte o verde-limão.
///
/// É feito só com widgets comuns (Row, Column, Container), sem pacote.
class CalendarioConstancia extends StatelessWidget {
  /// Resultado de gradeDoCalendario: colunas (semanas) com 7 valores cada.
  /// null = dia que ainda não chegou.
  final List<List<int?>> grade;

  /// Segunda-feira da primeira coluna (para calcular a data de cada dia).
  final DateTime inicio;

  const CalendarioConstancia({
    super.key,
    required this.grade,
    required this.inicio,
  });

  static const _letrasDias = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
  static const _espaco = 4.0;

  Color _corDoDia(BuildContext context, int? treinos) {
    final vazio = Theme.of(context).colorScheme.surfaceContainerHigh;
    if (treinos == null) return Colors.transparent; // dia futuro
    if (treinos == 0) return vazio;
    if (treinos == 1) return CoresApp.limao.withValues(alpha: 0.55);
    return CoresApp.limao; // 2 ou mais treinos no mesmo dia
  }

  String _dica(DateTime dia, int treinos) {
    final nome = Treino.diasDaSemana[dia.weekday].substring(0, 3);
    final data =
        '${dia.day.toString().padLeft(2, '0')}/'
        '${dia.month.toString().padLeft(2, '0')}';
    final texto = treinos == 0
        ? 'sem treino'
        : (treinos == 1 ? '1 treino' : '$treinos treinos');
    return '$nome, $data · $texto';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hoje = DateTime.now();
    final estiloLetra = tema.textTheme.labelSmall?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );

    // LayoutBuilder informa a largura disponível; com ela calculamos o
    // tamanho do quadradinho para as 12 semanas caberem em qualquer celular.
    return LayoutBuilder(
      builder: (context, restricoes) {
        const larguraLetras = 18.0;
        final colunas = grade.length;
        final lado = ((restricoes.maxWidth - larguraLetras) / colunas - _espaco)
            .clamp(8.0, 28.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Coluna com as letras dos dias (S T Q Q S S D).
                SizedBox(
                  width: larguraLetras,
                  child: Column(
                    children: [
                      for (final letra in _letrasDias)
                        SizedBox(
                          height: lado + _espaco,
                          child: Center(child: Text(letra, style: estiloLetra)),
                        ),
                    ],
                  ),
                ),
                for (var c = 0; c < colunas; c++)
                  Column(
                    children: [
                      for (var d = 0; d < 7; d++)
                        _quadrado(context, c, d, lado, hoje),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Legenda: do mais fraco para o mais forte.
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Menos', style: estiloLetra),
                const SizedBox(width: 6),
                for (final treinos in [0, 1, 2])
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: _corDoDia(context, treinos),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                const SizedBox(width: 6),
                Text('Mais', style: estiloLetra),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _quadrado(
    BuildContext context,
    int coluna,
    int diaSemana,
    double lado,
    DateTime hoje,
  ) {
    final treinos = grade[coluna][diaSemana];
    final dia = DateTime(
      inicio.year,
      inicio.month,
      inicio.day + coluna * 7 + diaSemana,
    );
    final ehHoje =
        dia.year == hoje.year && dia.month == hoje.month && dia.day == hoje.day;

    final quadrado = Container(
      width: lado,
      height: lado,
      margin: const EdgeInsets.all(_espaco / 2),
      decoration: BoxDecoration(
        color: _corDoDia(context, treinos),
        borderRadius: BorderRadius.circular(lado / 4),
        // Hoje ganha um contorno laranja.
        border: ehHoje ? Border.all(color: CoresApp.laranja, width: 1.5) : null,
      ),
    );

    if (treinos == null) return quadrado;
    // Tooltip: tocando no quadradinho aparece a data e quantos treinos.
    return Tooltip(
      message: _dica(dia, treinos),
      triggerMode: TooltipTriggerMode.tap,
      child: quadrado,
    );
  }
}
