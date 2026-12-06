import 'package:material_ui/material_ui.dart';

import '../models/treino.dart';
import '../tema.dart';
import 'estilo_grupo.dart';

/// Cartão que resume um treino na lista da tela inicial.
///
/// O card não sabe o que acontece quando é tocado: quem usa passa a função
/// [aoTocar] (um "callback"). Assim o mesmo widget serve em qualquer tela,
/// e a decisão de navegar fica com a tela, não com o card.
class TreinoCard extends StatelessWidget {
  final Treino treino;
  final VoidCallback aoTocar;

  /// Destaca o card quando o treino é o do dia de hoje.
  final bool ehHoje;

  const TreinoCard({
    super.key,
    required this.treino,
    required this.aoTocar,
    this.ehHoje = false,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // Cor e ícone vêm do grupo muscular (Peito = vermelho, Costas = azul...).
    final estilo = EstiloGrupo.doGrupo(treino.grupoMuscular);
    final qtd = treino.exercicios.length;

    return Card(
      // O treino de hoje ganha uma borda limão.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: ehHoje
            ? const BorderSide(color: CoresApp.limao, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Quadrado com o ícone do grupo, no fundo a cor do grupo clarinha.
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: estilo.cor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(estilo.icone, color: estilo.cor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      treino.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      treino.grupoMuscular,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Wrap quebra para a linha de baixo se faltar espaço.
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Etiqueta(
                          texto: treino.nomeDiaSemana,
                          icone: Icons.calendar_today,
                        ),
                        _Etiqueta(
                          texto:
                              '$qtd ${qtd == 1 ? 'exercício' : 'exercícios'}',
                          icone: Icons.format_list_bulleted,
                        ),
                        if (ehHoje)
                          const _Etiqueta(texto: 'Hoje', destaque: true),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta pequena e arredondada ("Segunda", "3 exercícios", "Hoje").
class _Etiqueta extends StatelessWidget {
  final String texto;
  final IconData? icone;
  final bool destaque;

  const _Etiqueta({required this.texto, this.icone, this.destaque = false});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final corTexto = destaque
        ? Colors.black
        : tema.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: destaque
            ? CoresApp.limao
            : tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 12, color: corTexto),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: tema.textTheme.labelSmall?.copyWith(
              color: corTexto,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
