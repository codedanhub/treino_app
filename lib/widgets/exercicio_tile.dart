import 'package:material_ui/material_ui.dart';

import '../models/exercicio.dart';

/// Um exercício em forma de cartão: nome e "pílulas" com séries x
/// repetições, carga e descanso.
///
/// Usado na tela de detalhes (só leitura) e no formulário (com os botões de
/// editar e remover). Os callbacks são opcionais: se forem null, os botões
/// simplesmente não aparecem.
class ExercicioTile extends StatelessWidget {
  final Exercicio exercicio;
  final VoidCallback? aoEditar;
  final VoidCallback? aoRemover;

  /// Posição na lista (1, 2, 3...), mostrada no círculo à esquerda.
  final int? numero;

  const ExercicioTile({
    super.key,
    required this.exercicio,
    this.aoEditar,
    this.aoRemover,
    this.numero,
  });

  /// Mostra "40" em vez de "40.0" quando a carga é inteira.
  String _textoCarga(double carga) => carga == carga.roundToDouble()
      ? carga.toInt().toString()
      : carga.toString().replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final carga = exercicio.cargaKg;
    final descanso = exercicio.descansoSeg;

    return Card(
      child: InkWell(
        onTap: aoEditar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: tema.colorScheme.surfaceContainerHigh,
                foregroundColor: tema.colorScheme.primary,
                child: numero == null
                    ? const Icon(Icons.fitness_center, size: 18)
                    : Text(
                        '$numero',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercicio.nome,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Pilula(
                          icone: Icons.repeat,
                          texto:
                              '${exercicio.series} x ${exercicio.repeticoes}',
                        ),
                        if (carga != null)
                          _Pilula(
                            icone: Icons.fitness_center,
                            texto: '${_textoCarga(carga)} kg',
                          ),
                        if (descanso != null)
                          _Pilula(icone: Icons.timer, texto: '${descanso}s'),
                      ],
                    ),
                  ],
                ),
              ),
              if (aoRemover != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remover exercício',
                  onPressed: aoRemover,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pilula extends StatelessWidget {
  final IconData icone;
  final String texto;

  const _Pilula({required this.icone, required this.texto});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 13, color: tema.colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            texto,
            style: tema.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
