import 'package:material_ui/material_ui.dart';

import '../models/treino.dart';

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
    final cores = Theme.of(context).colorScheme;
    final qtd = treino.exercicios.length;

    return Card(
      // Cor diferente para o treino de hoje chamar a atenção.
      color: ehHoje ? cores.primaryContainer : null,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: cores.primary,
          foregroundColor: cores.onPrimary,
          // Três primeiras letras do dia: "Seg", "Ter"...
          child: Text(treino.nomeDiaSemana.substring(0, 3)),
        ),
        title: Text(treino.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${treino.nomeDiaSemana} · ${treino.grupoMuscular}\n'
          '$qtd ${qtd == 1 ? 'exercício' : 'exercícios'}'
          '${ehHoje ? ' · Hoje' : ''}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: aoTocar,
      ),
    );
  }
}
