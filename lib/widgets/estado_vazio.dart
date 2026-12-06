import 'package:material_ui/material_ui.dart';

/// Mensagem centralizada para quando uma lista não tem nada para mostrar.
///
/// É um StatelessWidget porque só exibe o que recebe: não guarda nenhum
/// dado que muda com o tempo. Fica em um arquivo próprio para ser reusado
/// na lista de treinos, na lista de exercícios, no progresso e nos erros.
class EstadoVazio extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String? mensagem;

  /// Botão opcional embaixo da mensagem (ex: "Limpar filtros").
  final Widget? acao;

  const EstadoVazio({
    super.key,
    required this.icone,
    required this.titulo,
    this.mensagem,
    this.acao,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      // Rola se faltar altura (ex: teclado aberto durante a busca), em vez
      // de dar overflow.
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ícone dentro de um círculo com a cor de destaque bem suave.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tema.colorScheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icone, size: 44, color: tema.colorScheme.primary),
              ),
              const SizedBox(height: 20),
              Text(
                titulo,
                style: tema.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              if (mensagem != null) ...[
                const SizedBox(height: 8),
                Text(
                  mensagem!,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (acao != null) ...[const SizedBox(height: 20), acao!],
            ],
          ),
        ),
      ),
    );
  }
}
