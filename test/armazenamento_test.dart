import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treino_app/models/exercicio.dart';
import 'package:treino_app/models/treino.dart';
import 'package:treino_app/services/treino_storage_service.dart';

void main() {
  // Simula o armazenamento do celular, começando vazio, a cada teste.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final treino = Treino(
    id: '1',
    nome: 'Treino A',
    diaSemana: DateTime.monday,
    grupoMuscular: 'Peito',
    exercicios: const [
      Exercicio(
        id: 'e1',
        nome: 'Supino reto',
        series: 4,
        repeticoes: 10,
        cargaKg: 40,
      ),
      Exercicio(
        id: 'e2',
        nome: 'Flexão',
        series: 3,
        repeticoes: 15,
      ), // sem carga
    ],
  );

  test('Treino vira Map e volta igual', () {
    final copia = Treino.fromMap(treino.toMap());
    expect(copia.nome, 'Treino A');
    expect(copia.nomeDiaSemana, 'Segunda');
    expect(copia.exercicios.length, 2);
    expect(copia.exercicios[0].cargaKg, 40);
    expect(copia.exercicios[1].cargaKg, isNull);
  });

  test('adicionar, atualizar e excluir treino', () async {
    final servico = TreinoStorageService();
    expect(await servico.carregarTreinos(), isEmpty);

    await servico.adicionarTreino(treino);
    expect((await servico.carregarTreinos()).single.nome, 'Treino A');

    await servico.atualizarTreino(treino.copyWith(nome: 'Treino A (novo)'));
    expect((await servico.carregarTreinos()).single.nome, 'Treino A (novo)');

    await servico.registrarSessao('1');
    expect((await servico.carregarSessoes()).length, 1);

    // Excluir o treino também apaga as sessões dele.
    await servico.excluirTreino('1');
    expect(await servico.carregarTreinos(), isEmpty);
    expect(await servico.carregarSessoes(), isEmpty);
  });
}
