import 'package:material_ui/material_ui.dart';

/// Cartãozinho com um número em destaque (ex: "3" / "semanas seguidas").
/// Usado no resumo da tela inicial e no topo da tela de progresso.
class CartaoEstatistica extends StatelessWidget {
  final IconData icone;
  final String valor;
  final String rotulo;
  final Color? cor;

  const CartaoEstatistica({
    super.key,
    required this.icone,
    required this.valor,
    required this.rotulo,
    this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final corIcone = cor ?? tema.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: corIcone, size: 22),
          const SizedBox(height: 10),
          // FittedBox diminui o número se ele não couber (ex: "120").
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            rotulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
