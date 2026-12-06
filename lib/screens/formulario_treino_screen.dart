import 'package:material_ui/material_ui.dart';

import '../models/exercicio.dart';
import '../models/treino.dart';
import '../services/treino_storage_service.dart';
import '../widgets/campo_numerico.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/exercicio_tile.dart';

/// Nome com pelo menos 3 letras. Fica fora das classes porque o formulário
/// do treino e o diálogo do exercício usam a mesma regra.
String? validarNome(String? valor) {
  final texto = (valor ?? '').trim();
  if (texto.isEmpty) return 'Campo obrigatório';
  if (texto.length < 3) return 'Use pelo menos 3 caracteres';
  return null;
}

/// Formulário para criar um treino novo ou editar um existente.
///
/// Se [treino] vier null, é um cadastro novo; se vier preenchido, é edição.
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

  /// Começa null num treino novo: o usuário precisa escolher o dia,
  /// e o validator do dropdown cobra isso.
  int? _diaSemana;
  List<Exercicio> _exercicios = [];
  bool _salvando = false;

  /// Antes da primeira tentativa de salvar, os erros não aparecem (para não
  /// mostrar "campo obrigatório" em um formulário que acabou de abrir).
  /// Depois dela, cada campo é revalidado enquanto o usuário digita.
  AutovalidateMode _modoValidacao = AutovalidateMode.disabled;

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
    // validate() roda o validator de cada campo do Form (inclusive o da
    // lista de exercícios) e mostra as mensagens. Se algum falhar, não salva.
    if (!_formKey.currentState!.validate()) {
      setState(() => _modoValidacao = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _salvando = true);

    final observacao = _observacaoController.text.trim();
    // Criamos o objeto direto (e não com copyWith) para conseguir apagar a
    // observação: no copyWith, passar null mantém o valor antigo.
    final treino = Treino(
      id: widget.treino?.id ?? TreinoStorageService.gerarId(),
      nome: _nomeController.text.trim(),
      // O "!" é seguro aqui: o validator do dropdown já garantiu que não é null.
      diaSemana: _diaSemana!,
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
      _mostrarErro(e.mensagem);
    } catch (_) {
      _mostrarErro('Ocorreu um erro inesperado ao salvar.');
    }
  }

  /// Em caso de erro, libera o botão de novo (para tentar outra vez) e
  /// mostra a mensagem em vermelho. Os dados digitados continuam na tela.
  void _mostrarErro(String mensagem) {
    if (!mounted) return;
    setState(() => _salvando = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    // PopScope impede sair da tela no meio do salvamento.
    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_ehEdicao ? 'Editar treino' : 'Novo treino'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: _modoValidacao,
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
                validator: validarNome,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _diaSemana,
                decoration: const InputDecoration(labelText: 'Dia da semana'),
                hint: const Text('Escolha o dia'),
                items: [
                  for (var dia = 1; dia <= 7; dia++)
                    DropdownMenuItem(
                      value: dia,
                      child: Text(Treino.diasDaSemana[dia]),
                    ),
                ],
                onChanged: (valor) => setState(() => _diaSemana = valor),
                validator: (valor) =>
                    valor == null ? 'Escolha o dia da semana' : null,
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
              // A lista de exercícios não é um campo de texto, mas também
              // precisa ser validada (pelo menos 1). O FormField faz ela
              // participar do validate() do Form, como os outros campos.
              FormField<List<Exercicio>>(
                validator: (_) => _exercicios.isEmpty
                    ? 'Adicione pelo menos 1 exercício'
                    : null,
                builder: (campo) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Exercícios (${_exercicios.length})',
                            style: tema.textTheme.titleMedium,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            await _abrirDialogoExercicio();
                            // Revalida para a mensagem sumir ao adicionar.
                            if (campo.hasError) campo.validate();
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Adicionar'),
                        ),
                      ],
                    ),
                    if (campo.hasError)
                      Text(
                        campo.errorText!,
                        // Mesmo tamanho e cor das mensagens dos outros campos.
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.error,
                        ),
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
                          numero: i + 1,
                          aoEditar: () => _abrirDialogoExercicio(indice: i),
                          aoRemover: () =>
                              setState(() => _exercicios.removeAt(i)),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Botão fixo embaixo: fica sempre visível, mesmo com muitos exercícios.
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              // null desabilita o botão enquanto está salvando: assim um
              // segundo toque rápido não cria o mesmo treino duas vezes.
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_salvando ? 'Salvando...' : 'Salvar treino'),
            ),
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
    _carga = TextEditingController(text: _textoCarga(e?.cargaKg));
    _descanso = TextEditingController(text: e?.descansoSeg?.toString() ?? '');
  }

  /// Mostra "40" em vez de "40.0" ao editar uma carga inteira.
  static String _textoCarga(double? carga) {
    if (carga == null) return '';
    return carga == carga.roundToDouble()
        ? carga.toInt().toString()
        : carga.toString();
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
    // Se algum campo estiver inválido, o diálogo continua aberto mostrando
    // as mensagens, e nada é devolvido para o formulário.
    if (!_formKey.currentState!.validate()) return;

    // Depois do validate(), os números obrigatórios com certeza são válidos.
    final exercicio = Exercicio(
      id: widget.exercicio?.id ?? TreinoStorageService.gerarId(),
      nome: _nome.text.trim(),
      series: CampoNumerico.converter(_series.text)!.toInt(),
      repeticoes: CampoNumerico.converter(_repeticoes.text)!.toInt(),
      cargaKg: CampoNumerico.converter(_carga.text, decimal: true)?.toDouble(),
      descansoSeg: CampoNumerico.converter(_descanso.text)?.toInt(),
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
        autovalidateMode: AutovalidateMode.onUserInteraction,
        // Rola caso o teclado ocupe espaço demais em telas pequenas.
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // Alinha pelo topo: se um campo mostrar erro e ficar mais alto,
            // o vizinho da mesma linha não desce junto.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome'),
                textCapitalization: TextCapitalization.sentences,
                autofocus: true,
                validator: validarNome,
              ),
              // Espaço entre as linhas para o rótulo flutuante não encostar
              // no campo de cima.
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CampoNumerico(
                      controller: _series,
                      rotulo: 'Séries',
                      minimo: 1,
                      maximo: 10,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CampoNumerico(
                      controller: _repeticoes,
                      rotulo: 'Repetições',
                      minimo: 1,
                      maximo: 100,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    // Opcional: exercício sem peso (flexão) fica vazio.
                    child: CampoNumerico(
                      controller: _carga,
                      rotulo: 'Carga',
                      sufixo: 'kg',
                      obrigatorio: false,
                      decimal: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CampoNumerico(
                      controller: _descanso,
                      rotulo: 'Descanso',
                      sufixo: 's',
                      obrigatorio: false,
                      maximo: 600,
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
