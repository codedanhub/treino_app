import 'package:material_ui/material_ui.dart';

import '../models/treino.dart';
import '../services/treino_storage_service.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/exercicio_tile.dart';
import 'formulario_treino_screen.dart';

/// Mostra um treino com todos os exercícios e as ações sobre ele.
///
/// Recebe o [treino] pelo construtor (enviado pelo Navigator.push da lista).
/// É StatefulWidget porque, depois de editar, o treino mostrado muda.
class DetalhesTreinoScreen extends StatefulWidget {
  final Treino treino;

  const DetalhesTreinoScreen({super.key, required this.treino});

  @override
  State<DetalhesTreinoScreen> createState() => _DetalhesTreinoScreenState();
}

class _DetalhesTreinoScreenState extends State<DetalhesTreinoScreen> {
  final _storage = TreinoStorageService();

  /// Cópia local do treino. Começa com o que veio da lista e é trocada
  /// quando o usuário edita (widget.treino é final e não pode mudar).
  late Treino _treino;

  @override
  void initState() {
    super.initState();
    _treino = widget.treino;
  }

  Future<void> _editar() async {
    // O formulário devolve o treino salvo, ou null se o usuário voltou
    // sem salvar.
    final atualizado = await Navigator.push<Treino>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioTreinoScreen(treino: _treino),
      ),
    );
    if (atualizado != null) {
      setState(() => _treino = atualizado);
    }
  }

  Future<void> _excluir() async {
    // showDialog também devolve um valor: true se confirmou.
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: const Text('Excluir treino?'),
        content: Text(
          'O treino "${_treino.nome}" e o histórico dele serão apagados. '
          'Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contextoDialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contextoDialogo, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await _storage.excluirTreino(_treino.id);
      if (!mounted) return;
      // Fecha esta tela avisando a lista que o treino foi excluído.
      Navigator.pop(context, 'excluido');
    } on StorageException catch (e) {
      _mostrarMensagem(e.mensagem);
    }
  }

  Future<void> _registrarHoje() async {
    try {
      await _storage.registrarSessao(_treino.id);
      _mostrarMensagem('Treino de hoje registrado!');
    } on StorageException catch (e) {
      _mostrarMensagem(e.mensagem);
    }
  }

  void _mostrarMensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_treino.nome),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar',
            onPressed: _editar,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Excluir',
            onPressed: _excluir,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabeçalho com as informações gerais do treino
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_treino.nomeDiaSemana} · ${_treino.grupoMuscular}',
                  style: tema.textTheme.titleMedium,
                ),
                if (_treino.observacao != null &&
                    _treino.observacao!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_treino.observacao!, style: tema.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          // Expanded faz a lista ocupar o espaço que sobra e rolar,
          // evitando overflow quando há muitos exercícios.
          Expanded(
            child: _treino.exercicios.isEmpty
                ? const EstadoVazio(
                    icone: Icons.list_alt,
                    titulo: 'Nenhum exercício neste treino',
                    mensagem: 'Toque em editar para adicionar exercícios.',
                  )
                : ListView.separated(
                    itemCount: _treino.exercicios.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, indice) =>
                        ExercicioTile(exercicio: _treino.exercicios[indice]),
                  ),
          ),
        ],
      ),
      // SafeArea evita que o botão fique embaixo da barra de navegação.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _registrarHoje,
            icon: const Icon(Icons.check_circle),
            label: const Text('Registrar treino de hoje'),
          ),
        ),
      ),
    );
  }
}
