import 'package:material_ui/material_ui.dart';

import '../models/exercicio.dart';
import '../models/treino.dart';
import '../services/treino_storage_service.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/exercicio_tile.dart';

/// Formulário para criar um treino novo ou editar um existente.
///
/// Se [treino] vier null, é um cadastro novo; se vier preenchido, é edição.
/// Por enquanto a validação é só o básico (campos obrigatórios); a validação
/// completa dos números entra na próxima etapa, usando o mesmo Form.
class FormularioTreinoScreen extends StatefulWidget {
  final Treino? treino;

  const FormularioTreinoScreen({super.key, this.treino});

  @override
  State<FormularioTreinoScreen> createState() => _FormularioTreinoScreenState();
}

class _FormularioTreinoScreenState extends State<FormularioTreinoScreen> {
  final _storage = TreinoStorageService();

  /// A chave dá acesso ao Form para chamar validate() na hora de salvar.
  final _formKey = GlobalKey<FormState>();

  // Os controllers guardam o texto digitado em cada campo.
  final _nomeController = TextEditingController();
  final _grupoController = TextEditingController();
  final _observacaoController = TextEditingController();

  int _diaSemana = DateTime.now().weekday;
  List<Exercicio> _exercicios = [];
  bool _salvando = false;

  bool get _ehEdicao => widget.treino != null;

  @override
  void initState() {
    super.initState();
    // Na edição, preenche os campos com os dados atuais do treino.
    final treino = widget.treino;
    if (treino != null) {
      _nomeController.text = treino.nome;
      _grupoController.text = treino.grupoMuscular;
      _observacaoController.text = treino.observacao ?? '';
      _diaSemana = treino.diaSemana;
      // Cópia da lista, para não alterar o treino original antes de salvar.
      _exercicios = List.of(treino.exercicios);
    }
  }

  /// Controllers precisam ser liberados quando a tela sai da memória.
  @override
  void dispose() {
    _nomeController.dispose();
    _grupoController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) return 'Campo obrigatório';
    return null;
  }

  /// Abre o diálogo de exercício. Se [indice] vier, edita o exercício
  /// daquela posição; senão, adiciona um novo no fim da lista.
  Future<void> _abrirDialogoExercicio({int? indice}) async {
    final exercicio = await showDialog<Exercicio>(
      context: context,
      builder: (_) => _DialogoExercicio(
        exercicio: indice == null ? null : _exercicios[indice],
      ),
    );
    if (exercicio == null) return; // cancelou

    setState(() {
      if (indice == null) {
        _exercicios.add(exercicio);
      } else {
        _exercicios[indice] = exercicio;
      }
    });
  }

  Future<void> _salvar() async {
    // validate() roda o validator de cada TextFormField e mostra os erros.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final observacao = _observacaoController.text.trim();
    // Criamos o objeto direto (e não com copyWith) para conseguir apagar a
    // observação: no copyWith, passar null mantém o valor antigo.
    final treino = Treino(
      id: widget.treino?.id ?? TreinoStorageService.gerarId(),
      nome: _nomeController.text.trim(),
      diaSemana: _diaSemana,
      grupoMuscular: _grupoController.text.trim(),
      exercicios: _exercicios,
      observacao: observacao.isEmpty ? null : observacao,
    );

    try {
      if (_ehEdicao) {
        await _storage.atualizarTreino(treino);
      } else {
        await _storage.adicionarTreino(treino);
      }
      if (!mounted) return;
      // Volta para a tela anterior entregando o treino salvo.
      Navigator.pop(context, treino);
    } on StorageException catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.mensagem)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_ehEdicao ? 'Editar treino' : 'Novo treino')),
      body: Form(
        key: _formKey,
        // ListView para a tela rolar quando o teclado abre (evita overflow).
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome do treino',
                hintText: 'Ex: Treino A',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: _obrigatorio,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _diaSemana,
              decoration: const InputDecoration(labelText: 'Dia da semana'),
              items: [
                for (var dia = 1; dia <= 7; dia++)
                  DropdownMenuItem(
                    value: dia,
                    child: Text(Treino.diasDaSemana[dia]),
                  ),
              ],
              onChanged: (valor) {
                if (valor != null) setState(() => _diaSemana = valor);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _grupoController,
              decoration: const InputDecoration(
                labelText: 'Grupo muscular',
                hintText: 'Ex: Peito e tríceps',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: _obrigatorio,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _observacaoController,
              decoration: const InputDecoration(
                labelText: 'Observação (opcional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Exercícios (${_exercicios.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _abrirDialogoExercicio(),
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar'),
                ),
              ],
            ),
            if (_exercicios.isEmpty)
              const EstadoVazio(
                icone: Icons.list_alt,
                titulo: 'Nenhum exercício ainda',
              )
            else
              for (var i = 0; i < _exercicios.length; i++)
                ExercicioTile(
                  exercicio: _exercicios[i],
                  aoEditar: () => _abrirDialogoExercicio(indice: i),
                  aoRemover: () => setState(() => _exercicios.removeAt(i)),
                ),
          ],
        ),
      ),
      // Botão fixo embaixo: fica sempre visível, mesmo com muitos exercícios.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            // null desabilita o botão enquanto está salvando.
            onPressed: _salvando ? null : _salvar,
            icon: const Icon(Icons.save),
            label: const Text('Salvar treino'),
          ),
        ),
      ),
    );
  }
}

/// Diálogo com os campos de um exercício. Devolve o Exercicio pelo
/// Navigator.pop, ou null se o usuário cancelar.
///
/// Fica neste arquivo (e com "_" no nome, que o torna privado) porque só
/// o formulário usa.
class _DialogoExercicio extends StatefulWidget {
  final Exercicio? exercicio;

  const _DialogoExercicio({this.exercicio});

  @override
  State<_DialogoExercicio> createState() => _DialogoExercicioState();
}

class _DialogoExercicioState extends State<_DialogoExercicio> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _series;
  late final TextEditingController _repeticoes;
  late final TextEditingController _carga;
  late final TextEditingController _descanso;

  @override
  void initState() {
    super.initState();
    final e = widget.exercicio;
    _nome = TextEditingController(text: e?.nome ?? '');
    _series = TextEditingController(text: e?.series.toString() ?? '3');
    _repeticoes = TextEditingController(text: e?.repeticoes.toString() ?? '10');
    _carga = TextEditingController(text: e?.cargaKg?.toString() ?? '');
    _descanso = TextEditingController(text: e?.descansoSeg?.toString() ?? '');
  }

  @override
  void dispose() {
    _nome.dispose();
    _series.dispose();
    _repeticoes.dispose();
    _carga.dispose();
    _descanso.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (!_formKey.currentState!.validate()) return;

    // Por enquanto, número inválido vira o valor padrão. A validação de
    // verdade (com mensagens de erro) vem na próxima etapa.
    final exercicio = Exercicio(
      id: widget.exercicio?.id ?? TreinoStorageService.gerarId(),
      nome: _nome.text.trim(),
      series: int.tryParse(_series.text) ?? 3,
      repeticoes: int.tryParse(_repeticoes.text) ?? 10,
      // Aceita vírgula ou ponto: "42,5" e "42.5".
      cargaKg: double.tryParse(_carga.text.replaceAll(',', '.')),
      descansoSeg: int.tryParse(_descanso.text),
    );
    Navigator.pop(context, exercicio);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.exercicio == null ? 'Novo exercício' : 'Editar exercício',
      ),
      content: Form(
        key: _formKey,
        // Rola caso o teclado ocupe espaço demais em telas pequenas.
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome'),
                textCapitalization: TextCapitalization.sentences,
                autofocus: true,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Campo obrigatório'
                    : null,
              ),
              // Espaço entre as linhas para o rótulo flutuante não encostar
              // no campo de cima.
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _series,
                      decoration: const InputDecoration(labelText: 'Séries'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _repeticoes,
                      decoration: const InputDecoration(
                        labelText: 'Repetições',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _carga,
                      // Rótulo curto + sufixo, para caber em meia largura.
                      decoration: const InputDecoration(
                        labelText: 'Carga',
                        suffixText: 'kg',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _descanso,
                      decoration: const InputDecoration(
                        labelText: 'Descanso',
                        suffixText: 's',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirmar, child: const Text('OK')),
      ],
    );
  }
}
