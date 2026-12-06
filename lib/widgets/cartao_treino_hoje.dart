import 'package:material_ui/material_ui.dart';

import '../models/treino.dart';
import '../services/textos.dart';
import '../tema.dart';

/// Cartão de destaque no topo da tela inicial.
///
/// Se existe treino marcado para o dia da semana de hoje, mostra ele com o
/// degradê da marca e o botão "Ver treino". Senão, mostra "Dia de descanso".
class CartaoTreinoHoje extends StatelessWidget {
  /// Treino de hoje, ou null se hoje é dia de descanso.
  final Treino? treino;
  final VoidCallback? aoAbrir;

  const CartaoTreinoHoje({super.key, required this.treino, this.aoAbrir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final treinoHoje = treino;

    if (treinoHoje == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            const Icon(Icons.bedtime, size: 36, color: CoresApp.laranja),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dia de descanso',
                    style: tema.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nenhum treino marcado para hoje. Recuperar também faz '
                    'parte do treino!',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Texto preto sobre o degradê limão/laranja, para ter bom contraste.
    const corTexto = Colors.black;
    final qtd = treinoHoje.exercicios.length;

    return Container(
      decoration: BoxDecoration(
        gradient: CoresApp.degrade,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TREINO DE HOJE',
            style: tema.textTheme.labelMedium?.copyWith(
              color: corTexto,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            treinoHoje.nome,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.headlineSmall?.copyWith(
              color: corTexto,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${treinoHoje.grupoMuscular} · '
            '${contar(qtd, 'exercício', 'exercícios')}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: corTexto.withValues(alpha: 0.75),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: aoAbrir,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: CoresApp.limao,
              minimumSize: const Size(0, 44),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Ver treino'),
          ),
        ],
      ),
    );
  }
}
