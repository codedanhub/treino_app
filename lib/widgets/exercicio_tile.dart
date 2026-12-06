import 'package:material_ui/material_ui.dart';

import '../models/exercicio.dart';

/// Linha que mostra um exercício: nome, séries x repetições, carga e descanso.
///
/// Usada na tela de detalhes (só leitura) e no formulário (com os botões de
/// editar e remover). Os callbacks são opcionais: se forem null, os botões
/// simplesmente não aparecem.
class ExercicioTile extends StatelessWidget {
  final Exercicio exercicio;
  final VoidCallback? aoEditar;
  final VoidCallback? aoRemover;

  const ExercicioTile({
    super.key,
    required this.exercicio,
    this.aoEditar,
    this.aoRemover,
  });

  /// Monta o texto de detalhes só com as informações que existem.
  String get _detalhes {
    final partes = <String>['${exercicio.series} x ${exercicio.repeticoes}'];
    if (exercicio.cargaKg != null) {
      // Mostra "40 kg" em vez de "40.0 kg" quando a carga é inteira.
      final carga = exercicio.cargaKg!;
      final texto = carga == carga.roundToDouble()
          ? carga.toInt().toString()
          : carga.toString();
      partes.add('$texto kg');
    }
    if (exercicio.descansoSeg != null) {
      partes.add('${exercicio.descansoSeg}s descanso');
    }
    return partes.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.fitness_center),
      title: Text(exercicio.nome),
      subtitle: Text(_detalhes),
      onTap: aoEditar,
      trailing: aoRemover == null
          ? null
          : IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remover exercício',
              onPressed: aoRemover,
            ),
    );
  }
}
