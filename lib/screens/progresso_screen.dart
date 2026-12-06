import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/sessao_treino.dart';
import '../models/treino.dart';
import '../services/estatisticas.dart';
import '../services/treino_storage_service.dart';
import '../tema.dart';
import '../widgets/cartao_estatistica.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/progresso/calendario_constancia.dart';
import '../widgets/progresso/grafico_grupos.dart';
import '../widgets/progresso/grafico_semanas.dart';

/// Tudo o que a tela precisa, carregado de uma vez: as sessões e os treinos
/// (para saber o nome e o grupo muscular de cada sessão).
class _DadosProgresso {
  final List<SessaoTreino> sessoes;
  final List<Treino> treinos;

  const _DadosProgresso(this.sessoes, this.treinos);
}

/// Tela de progresso (recurso adicional do app). Mostra, de cima para baixo:
/// 1) três números: total de treinos, sequência atual e melhor semana;
/// 2) o calendário de constância das últimas 12 semanas (mapa de calor);
/// 3) o gráfico de barras por semana (toque numa barra para ver a lista);
/// 4) a rosca dos grupos musculares (toque numa fatia para destacar).
///
/// Os cálculos ficam em services/estatisticas.dart (funções puras, testadas
/// em test/estatisticas_test.dart); aqui só desenhamos o resultado.
class ProgressoScreen extends StatefulWidget {
  const ProgressoScreen({super.key});

  @override
  State<ProgressoScreen> createState() => _ProgressoScreenState();
}

class _ProgressoScreenState extends State<ProgressoScreen> {
  /// Quantas semanas aparecem no gráfico de barras e no calendário.
  static const _semanasNoGrafico = 8;
  static const _semanasNoCalendario = 12;

  final _storage = TreinoStorageService();
  late Future<_DadosProgresso> _futuroDados;

  /// Índice da barra tocada (0 = semana mais antiga), ou null se nenhuma.
  int? _semanaSelecionada;

  static final _formatoDia = DateFormat('dd/MM');

  @override
  void initState() {
    super.initState();
    _futuroDados = _carregar();
  }

  Future<_DadosProgresso> _carregar() async {
    final sessoes = await _storage.carregarSessoes();
    final treinos = await _storage.carregarTreinos();
    return _DadosProgresso(sessoes, treinos);
  }

  void _recarregar() {
    setState(() {
      _semanaSelecionada = null;
      _futuroDados = _carregar();
    });
  }

  String _intervalo(ResumoSemana semana) =>
      '${_formatoDia.format(semana.inicio)} a ${_formatoDia.format(semana.fim)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu progresso')),
      body: FutureBuilder<_DadosProgresso>(
        future: _futuroDados,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final erro = snapshot.error;
            return EstadoVazio(
              icone: Icons.error_outline,
              titulo: 'Erro ao carregar o histórico',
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

          final dados = snapshot.data!;
          if (dados.sessoes.isEmpty) {
            return const EstadoVazio(
              icone: Icons.insights,
              titulo: 'Registre um treino para ver seu progresso',
              mensagem:
                  'Abra um treino e toque em "Registrar treino de hoje". '
                  'Cada registro aparece no calendário e nos gráficos.',
            );
          }

          return _construirConteudo(dados);
        },
      ),
    );
  }

  /// Tudo dentro de um ListView para rolar em telas pequenas sem overflow.
  Widget _construirConteudo(_DadosProgresso dados) {
    final sessoes = dados.sessoes;
    final agora = DateTime.now();

    // Map id -> treino, para achar o nome e o grupo de cada sessão.
    final nomes = {for (final t in dados.treinos) t.id: t.nome};
    final grupos = {for (final t in dados.treinos) t.id: t.grupoMuscular};

    final semanas = sessoesPorSemana(sessoes, quantidade: _semanasNoGrafico);
    final sequencia = sequenciaDeSemanas(sessoes);
    final melhor = melhorSemana(sessoes);

    // Segunda-feira da primeira coluna do calendário: a desta semana menos
    // 11 semanas.
    final segundaAtual = inicioDaSemana(agora);
    final inicioCalendario = DateTime(
      segundaAtual.year,
      segundaAtual.month,
      segundaAtual.day - (_semanasNoCalendario - 1) * 7,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // 1) Os três números em destaque. IntrinsicHeight + stretch deixa os
        // três cartões com a mesma altura, mesmo quando um rótulo quebra
        // em duas linhas e outro não.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CartaoEstatistica(
                  icone: Icons.check_circle,
                  valor: '${sessoes.length}',
                  rotulo: 'treinos no total',
                ),
              ),
              const SizedBox(width: 10),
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
              const SizedBox(width: 10),
              Expanded(
                child: CartaoEstatistica(
                  icone: Icons.emoji_events,
                  cor: const Color(0xFFFFC145),
                  valor: '$melhor',
                  rotulo: 'na melhor semana',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2) Calendário de constância.
        _Secao(
          titulo: 'Constância',
          subtitulo: 'Últimas $_semanasNoCalendario semanas · toque num dia',
          child: CalendarioConstancia(
            grade: gradeDoCalendario(sessoes, semanas: _semanasNoCalendario),
            inicio: inicioCalendario,
          ),
        ),
        const SizedBox(height: 16),

        // 3) Barras por semana + lista da semana tocada.
        _Secao(
          titulo: 'Treinos por semana',
          subtitulo: 'Toque numa barra para ver os treinos',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // O gráfico precisa de uma altura definida dentro do ListView.
              SizedBox(
                height: 200,
                child: GraficoSemanas(
                  semanas: semanas,
                  selecionada: _semanaSelecionada,
                  aoSelecionar: (indice) =>
                      setState(() => _semanaSelecionada = indice),
                ),
              ),
              const SizedBox(height: 8),
              _construirDetalhesSemana(semanas, nomes),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4) Rosca dos grupos musculares.
        _Secao(
          titulo: 'Grupos musculares',
          subtitulo: 'O que você mais treinou · toque numa fatia',
          child: GraficoGrupos(
            distribuicao: distribuicaoPorGrupo(sessoes, grupos),
          ),
        ),
      ],
    );
  }

  /// Lista os treinos feitos na semana da barra tocada.
  Widget _construirDetalhesSemana(
    List<ResumoSemana> semanas,
    Map<String, String> nomesTreinos,
  ) {
    final tema = Theme.of(context);
    final indice = _semanaSelecionada;
    final cinza = tema.colorScheme.onSurfaceVariant;

    if (indice == null) {
      return Row(
        children: [
          Icon(Icons.touch_app, size: 18, color: cinza),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Toque em uma barra para ver os treinos da semana.',
              style: tema.textTheme.bodySmall?.copyWith(color: cinza),
            ),
          ),
        ],
      );
    }

    final semana = semanas[indice];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Semana de ${_intervalo(semana)}',
          style: tema.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        if (semana.sessoes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Nenhum treino registrado nesta semana.',
              style: TextStyle(color: cinza),
            ),
          )
        else
          for (final sessao in semana.sessoes)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.check_circle, color: CoresApp.limao),
              // Se o treino foi apagado, o nome não existe mais no Map.
              title: Text(nomesTreinos[sessao.treinoId] ?? 'Treino removido'),
              subtitle: Text(
                '${Treino.diasDaSemana[sessao.data.weekday]}, '
                '${_formatoDia.format(sessao.data)}',
              ),
            ),
      ],
    );
  }
}

/// Cartão arredondado com título e subtítulo, usado em cada parte da tela.
class _Secao extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final Widget child;

  const _Secao({
    required this.titulo,
    required this.subtitulo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: tema.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitulo,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
