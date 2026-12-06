import 'package:material_ui/material_ui.dart';

/// Mensagem centralizada para quando uma lista não tem nada para mostrar.
///
/// É um StatelessWidget porque só exibe o que recebe: não guarda nenhum
/// dado que muda com o tempo. Fica em um arquivo próprio para ser reusado
/// na lista de treinos, na lista de exercícios e, mais tarde, no histórico.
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
              Icon(icone, size: 72, color: tema.colorScheme.outline),
              const SizedBox(height: 16),
              Text(
                titulo,
                style: tema.textTheme.titleMedium,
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
              if (acao != null) ...[const SizedBox(height: 16), acao!],
            ],
          ),
        ),
      ),
    );
  }
}
