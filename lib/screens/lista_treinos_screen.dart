import 'package:material_ui/material_ui.dart';

import '../models/sessao_treino.dart';
import '../models/treino.dart';
import '../services/datas.dart';
import '../services/estatisticas.dart';
import '../services/filtro_treinos.dart';
import '../services/treino_storage_service.dart';
import '../tema.dart';
import '../widgets/cartao_estatistica.dart';
import '../widgets/cartao_treino_hoje.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/treino_card.dart';
import 'detalhes_treino_screen.dart';
import 'formulario_treino_screen.dart';
import 'progresso_screen.dart';

/// O que a tela inicial carrega: os treinos (lista) e as sessões (para o
/// resumo da semana).
class _DadosInicio {
  final List<Treino> treinos;
  final List<SessaoTreino> sessoes;

  const _DadosInicio(this.treinos, this.sessoes);
}

/// Tela inicial: treino de hoje, resumo da semana e a lista de treinos com
/// busca e filtro por dia.
///
/// É um StatefulWidget porque a lista muda (quando um treino é criado,
/// editado ou excluído) e também a busca e o filtro escolhidos.
class ListaTreinosScreen extends StatefulWidget {
  const ListaTreinosScreen({super.key});

  @override
  State<ListaTreinosScreen> createState() => _ListaTreinosScreenState();
}

class _ListaTreinosScreenState extends State<ListaTreinosScreen> {
  final _storage = TreinoStorageService();
  final _buscaController = TextEditingController();

  /// Guardamos o Future em uma variável em vez de chamar o carregamento
  /// dentro do build. Se chamássemos no build, cada redesenho (por exemplo,
  /// a cada letra digitada na busca) leria o armazenamento de novo.
  late Future<_DadosInicio> _futuroDados;

  /// Filtros escolhidos. null em _diaFiltro significa "todos os dias".
  String _busca = '';
  int? _diaFiltro;

  bool get _temFiltro => _busca.isNotEmpty || _diaFiltro != null;

  @override
  void initState() {
    super.initState();
    _futuroDados = _carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<_DadosInicio> _carregar() async {
    final treinos = await _storage.carregarTreinos();
    final sessoes = await _storage.carregarSessoes();
    return _DadosInicio(treinos, sessoes);
  }

  /// Troca o Future e chama setState: o FutureBuilder percebe o Future novo
  /// e mostra a lista atualizada, sem precisar reiniciar o app.
  void _recarregar() {
    setState(() {
      _futuroDados = _carregar();
    });
  }

  void _limparFiltros() {
    _buscaController.clear();
    setState(() {
      _busca = '';
      _diaFiltro = null;
    });
  }

  Future<void> _abrirFormulario() async {
    // "await" espera o usuário voltar da tela de formulário. Ela devolve o
    // treino salvo, ou null se o usuário voltou sem salvar.
    final criado = await Navigator.push<Treino>(
      context,
      MaterialPageRoute(builder: (_) => const FormularioTreinoScreen()),
    );
    _recarregar();

    if (criado != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Treino "${criado.nome}" criado.')),
      );
    }
  }

  Future<void> _abrirDetalhes(Treino treino) async {
    // O treino vai para a próxima tela pelo construtor.
    final resultado = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DetalhesTreinoScreen(treino: treino)),
    );
    // Recarrega também as sessões: se o usuário registrou o treino de hoje,
    // o resumo da semana já aparece atualizado.
    _recarregar();

    // A tela de detalhes devolve 'excluido' quando o treino foi apagado.
    // "mounted" confere se esta tela ainda existe depois do await.
    if (resultado == 'excluido' && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Treino "${treino.nome}" excluído.')),
      );
    }
  }

  Future<void> _abrirProgresso() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProgressoScreen()),
    );
  }

  /// Saudação, cartão "Treino de hoje" e os dois números da semana.
  Widget _construirCabecalho(_DadosInicio dados) {
    final tema = Theme.of(context);
    final agora = DateTime.now();

    // Treino de hoje: o primeiro (por nome) marcado para o dia de hoje.
    final deHoje = filtrarTreinos(dados.treinos, diaSemana: agora.weekday);
    final treinoHoje = deHoje.isEmpty ? null : deHoje.first;

    final naSemana = treinosNaSemana(dados.sessoes);
    final sequencia = sequenciaDeSemanas(dados.sessoes);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${saudacao(agora)}!',
            style: tema.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            dataPorExtenso(agora),
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          CartaoTreinoHoje(
            treino: treinoHoje,
            aoAbrir: treinoHoje == null
                ? null
                : () => _abrirDetalhes(treinoHoje),
          ),
          const SizedBox(height: 12),
          // Os dois números levam para a tela de progresso ao tocar.
          GestureDetector(
            onTap: _abrirProgresso,
            child: Row(
              children: [
                Expanded(
                  child: CartaoEstatistica(
                    icone: Icons.check_circle,
                    valor: '$naSemana',
                    rotulo: naSemana == 1
                        ? 'treino nesta semana'
                        : 'treinos nesta semana',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CartaoEstatistica(
                    icone: Icons.local_fire_department,
                    cor: CoresApp.laranja,
                    valor: '$sequencia',
                    rotulo: sequencia == 1
                        ? 'semana seguida'
                        : 'semanas seguidas',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Minha rotina',
            style: tema.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  /// Campo de busca + linha de chips com os dias da semana.
  Widget _construirFiltros() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _buscaController,
            decoration: InputDecoration(
              hintText: 'Buscar por nome ou grupo muscular',
              prefixIcon: const Icon(Icons.search),
              // O "x" só aparece quando há texto digitado.
              suffixIcon: _busca.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Limpar busca',
                      onPressed: () {
                        _buscaController.clear();
                        setState(() => _busca = '');
                      },
                    ),
            ),
            // A cada letra, guarda o texto e redesenha. Como o Future não
            // muda, o FutureBuilder só refiltra a lista que já está na memória.
            onChanged: (texto) => setState(() => _busca = texto),
          ),
        ),
        // Rolagem horizontal: os 8 chips não cabem lado a lado no celular.
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              _chipDia(null, 'Todos'),
              for (var dia = 1; dia <= 7; dia++)
                _chipDia(dia, Treino.diasDaSemana[dia].substring(0, 3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chipDia(int? dia, String rotulo) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(rotulo),
        selected: _diaFiltro == dia,
        onSelected: (_) => setState(() => _diaFiltro = dia),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Treinos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights),
            tooltip: 'Meu progresso',
            onPressed: _abrirProgresso,
          ),
        ],
      ),
      body: FutureBuilder<_DadosInicio>(
        future: _futuroDados,
        builder: (context, snapshot) {
          // 1) Ainda carregando
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Deu erro ao ler o armazenamento. O serviço lança
          // StorageException com uma mensagem pronta para o usuário.
          if (snapshot.hasError) {
            final erro = snapshot.error;
            return EstadoVazio(
              icone: Icons.error_outline,
              titulo: 'Erro ao carregar os treinos',
              mensagem: erro is StorageException
                  ? erro.mensagem
                  : 'Ocorreu um erro inesperado.',
              acao: FilledButton.icon(
                onPressed: _recarregar,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            );
          }

          // 3) Carregou, mas não há nenhum treino salvo
          final dados = snapshot.data!;
          if (dados.treinos.isEmpty) {
            return const EstadoVazio(
              icone: Icons.fitness_center,
              titulo: 'Nenhum treino cadastrado',
              mensagem:
                  'Toque em "Novo treino" para montar a sua rotina da semana.',
            );
          }

          // 4) Há treinos: aplica busca e filtro (e a ordenação)
          final treinos = filtrarTreinos(
            dados.treinos,
            busca: _busca,
            diaSemana: _diaFiltro,
          );
          final hoje = DateTime.now().weekday;

          // CustomScrollView junta várias partes ("slivers") em uma única
          // rolagem: o cabeçalho sobe junto com a lista, então nada fica
          // espremido quando o teclado da busca abre.
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _construirCabecalho(dados)),
              SliverToBoxAdapter(child: _construirFiltros()),
              if (treinos.isEmpty)
                // 5) Há treinos, mas nenhum passou no filtro
                SliverFillRemaining(
                  hasScrollBody: false,
                  // Espaço embaixo para o botão "Limpar filtros" não ficar
                  // escondido atrás do botão "Novo treino".
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 96),
                    child: EstadoVazio(
                      icone: Icons.search_off,
                      titulo: 'Nenhum treino encontrado',
                      mensagem: 'Tente outra busca ou outro dia da semana.',
                      acao: _temFiltro
                          ? OutlinedButton(
                              onPressed: _limparFiltros,
                              child: const Text('Limpar filtros'),
                            )
                          : null,
                    ),
                  ),
                )
              else
                SliverPadding(
                  // Espaço embaixo para o último card não ficar atrás do
                  // botão "Novo treino".
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverList.builder(
                    itemCount: treinos.length,
                    itemBuilder: (context, indice) {
                      final treino = treinos[indice];
                      return TreinoCard(
                        treino: treino,
                        ehHoje: treino.diaSemana == hoje,
                        aoTocar: () => _abrirDetalhes(treino),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        tooltip: 'Novo treino',
        icon: const Icon(Icons.add),
        label: const Text(
          'Novo treino',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
