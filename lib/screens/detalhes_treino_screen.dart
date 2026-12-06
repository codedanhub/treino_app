import 'package:material_ui/material_ui.dart';

import '../models/treino.dart';
import '../services/treino_storage_service.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/estilo_grupo.dart';
import '../widgets/exercicio_tile.dart';
import 'formulario_treino_screen.dart';

/// Mostra um treino com todos os exercícios e as ações sobre ele.
///
/// Recebe o [treino] pelo construtor (enviado pelo Navigator.push da lista).
/// É StatefulWidget porque, depois de editar, o treino mostrado muda, e
/// porque precisa lembrar se há uma operação em andamento.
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

  /// true enquanto exclui ou registra. Serve para mostrar a barra de
  /// carregamento e desabilitar os botões, evitando dois toques seguidos
  /// (ex: registrar a mesma sessão duas vezes).
  bool _ocupado = false;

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
    if (atualizado != null && mounted) {
      setState(() => _treino = atualizado);
      _mostrarMensagem('Alterações salvas.');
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

    final deuCerto = await _executar(() => _storage.excluirTreino(_treino.id));
    if (deuCerto && mounted) {
      // Fecha esta tela avisando a lista que o treino foi excluído
      // (a lista é quem mostra o SnackBar de sucesso).
      Navigator.pop(context, 'excluido');
    }
  }

  Future<void> _registrarHoje() async {
    final deuCerto = await _executar(
      () => _storage.registrarSessao(_treino.id),
    );
    if (deuCerto) _mostrarMensagem('Treino de hoje registrado!');
  }

  /// Roda uma operação no armazenamento mostrando o carregamento e tratando
  /// o erro em um lugar só. Devolve true se deu certo.
  Future<bool> _executar(Future<void> Function() operacao) async {
    setState(() => _ocupado = true);
    try {
      await operacao();
      return true;
    } on StorageException catch (e) {
      _mostrarMensagem(e.mensagem, erro: true);
      return false;
    } catch (_) {
      _mostrarMensagem('Ocorreu um erro inesperado.', erro: true);
      return false;
    } finally {
      // finally roda sempre, com ou sem erro: a tela nunca fica travada.
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _mostrarMensagem(String texto, {bool erro = false}) {
    if (!mounted) return;
    final cores = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        // Erro em vermelho para não ser confundido com sucesso.
        backgroundColor: erro ? cores.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final observacao = _treino.observacao;
    final estilo = EstiloGrupo.doGrupo(_treino.grupoMuscular);

    // PopScope impede voltar no meio de uma exclusão.
    return PopScope(
      canPop: !_ocupado,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_treino.nome),
          actions: [
            // onPressed null desabilita o botão enquanto está ocupado.
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Editar',
              onPressed: _ocupado ? null : _editar,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Excluir',
              onPressed: _ocupado ? null : _excluir,
            ),
          ],
          // Barra fininha de carregamento logo abaixo do título.
          bottom: _ocupado
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(4),
                  child: LinearProgressIndicator(),
                )
              : null,
        ),
        // Tudo em um único ListView: cabeçalho e exercícios rolam juntos,
        // então uma observação longa não causa overflow.
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Cabeçalho com a cor e o ícone do grupo muscular.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    estilo.cor.withValues(alpha: 0.30),
                    tema.colorScheme.surfaceContainer,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: estilo.cor.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(estilo.icone, color: estilo.cor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _treino.grupoMuscular,
                              style: tema.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${_treino.nomeDiaSemana} · '
                              '${_treino.exercicios.length} '
                              '${_treino.exercicios.length == 1 ? 'exercício' : 'exercícios'}',
                              style: tema.textTheme.bodyMedium?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (observacao != null && observacao.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(observacao, style: tema.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Exercícios',
              style: tema.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (_treino.exercicios.isEmpty)
              const EstadoVazio(
                icone: Icons.list_alt,
                titulo: 'Nenhum exercício neste treino',
                mensagem: 'Toque em editar para adicionar exercícios.',
              )
            else
              for (var i = 0; i < _treino.exercicios.length; i++)
                ExercicioTile(exercicio: _treino.exercicios[i], numero: i + 1),
          ],
        ),
        // SafeArea evita que o botão fique embaixo da barra de navegação.
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: _ocupado ? null : _registrarHoje,
              // Enquanto grava, o ícone vira um indicador girando.
              icon: _ocupado
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle),
              label: const Text('Registrar treino de hoje'),
            ),
          ),
        ),
      ),
    );
  }
}
