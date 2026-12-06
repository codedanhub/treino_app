import 'package:material_ui/material_ui.dart';

import '../models/treino.dart';
import '../services/treino_storage_service.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/treino_card.dart';
import 'detalhes_treino_screen.dart';
import 'formulario_treino_screen.dart';

/// Tela inicial: lista os treinos da semana.
///
/// É um StatefulWidget porque a lista muda (quando um treino é criado,
/// editado ou excluído) e a tela precisa se redesenhar com setState.
class ListaTreinosScreen extends StatefulWidget {
  const ListaTreinosScreen({super.key});

  @override
  State<ListaTreinosScreen> createState() => _ListaTreinosScreenState();
}

class _ListaTreinosScreenState extends State<ListaTreinosScreen> {
  final _storage = TreinoStorageService();

  /// Guardamos o Future em uma variável em vez de chamar carregarTreinos()
  /// dentro do build. Se chamássemos no build, cada redesenho leria o
  /// armazenamento de novo. Assim só recarrega quando nós pedimos.
  late Future<List<Treino>> _futuroTreinos;

  @override
  void initState() {
    super.initState();
    _futuroTreinos = _carregarOrdenado();
  }

  Future<List<Treino>> _carregarOrdenado() async {
    final treinos = await _storage.carregarTreinos();
    // Ordena de segunda (1) a domingo (7).
    treinos.sort((a, b) => a.diaSemana.compareTo(b.diaSemana));
    return treinos;
  }

  /// Troca o Future e chama setState: o FutureBuilder percebe o Future novo
  /// e mostra a lista atualizada, sem precisar reiniciar o app.
  void _recarregar() {
    setState(() {
      _futuroTreinos = _carregarOrdenado();
    });
  }

  Future<void> _abrirFormulario() async {
    // "await" espera o usuário voltar da tela de formulário.
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FormularioTreinoScreen()),
    );
    _recarregar();
  }

  Future<void> _abrirDetalhes(Treino treino) async {
    // O treino vai para a próxima tela pelo construtor.
    final resultado = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DetalhesTreinoScreen(treino: treino)),
    );
    _recarregar();

    // A tela de detalhes devolve 'excluido' quando o treino foi apagado.
    // "mounted" confere se esta tela ainda existe depois do await.
    if (resultado == 'excluido' && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Treino "${treino.nome}" excluído.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus Treinos')),
      body: FutureBuilder<List<Treino>>(
        future: _futuroTreinos,
        builder: (context, snapshot) {
          // 1) Ainda carregando
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Deu erro ao ler o armazenamento
          if (snapshot.hasError) {
            return EstadoVazio(
              icone: Icons.error_outline,
              titulo: 'Erro ao carregar os treinos',
              mensagem: '${snapshot.error}',
            );
          }

          // 3) Carregou, mas a lista está vazia
          final treinos = snapshot.data ?? [];
          if (treinos.isEmpty) {
            return const EstadoVazio(
              icone: Icons.fitness_center,
              titulo: 'Nenhum treino cadastrado',
              mensagem: 'Toque no botão + para criar o seu primeiro treino.',
            );
          }

          // 4) Carregou com dados: mostra a lista
          final hoje = DateTime.now().weekday;
          return ListView.builder(
            // Espaço embaixo para o último card não ficar atrás do botão +.
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
            itemCount: treinos.length,
            itemBuilder: (context, indice) {
              final treino = treinos[indice];
              return TreinoCard(
                treino: treino,
                ehHoje: treino.diaSemana == hoje,
                aoTocar: () => _abrirDetalhes(treino),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        tooltip: 'Novo treino',
        child: const Icon(Icons.add),
      ),
    );
  }
}
