import 'exercicio.dart';

/// Um treino da rotina semanal (ex: "Treino A", segunda-feira, Peito),
/// com a lista de exercícios que o compõem.
class Treino {
  final String id;
  final String nome;

  /// Dia da semana de 1 (segunda) a 7 (domingo), o mesmo padrão do
  /// DateTime.weekday do Dart. Assim dá para comparar direto com a data de hoje.
  final int diaSemana;

  final String grupoMuscular;
  final List<Exercicio> exercicios;

  /// Observação livre, opcional.
  final String? observacao;

  const Treino({
    required this.id,
    required this.nome,
    required this.diaSemana,
    required this.grupoMuscular,
    this.exercicios = const [],
    this.observacao,
  });

  /// Nomes dos dias, para mostrar na tela. O índice 0 fica vazio para que
  /// diasDaSemana[1] seja "Segunda".
  static const List<String> diasDaSemana = [
    '',
    'Segunda',
    'Terça',
    'Quarta',
    'Quinta',
    'Sexta',
    'Sábado',
    'Domingo',
  ];

  String get nomeDiaSemana => diasDaSemana[diaSemana];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'diaSemana': diaSemana,
      'grupoMuscular': grupoMuscular,
      // A lista de exercícios também vira uma lista de Maps.
      'exercicios': exercicios.map((e) => e.toMap()).toList(),
      'observacao': observacao,
    };
  }

  factory Treino.fromMap(Map<String, dynamic> map) {
    final listaExercicios = (map['exercicios'] as List<dynamic>? ?? [])
        .map((e) => Exercicio.fromMap(e as Map<String, dynamic>))
        .toList();

    return Treino(
      id: map['id'] as String,
      nome: map['nome'] as String,
      diaSemana: map['diaSemana'] as int,
      grupoMuscular: map['grupoMuscular'] as String,
      exercicios: listaExercicios,
      observacao: map['observacao'] as String?,
    );
  }

  Treino copyWith({
    String? nome,
    int? diaSemana,
    String? grupoMuscular,
    List<Exercicio>? exercicios,
    String? observacao,
  }) {
    return Treino(
      id: id,
      nome: nome ?? this.nome,
      diaSemana: diaSemana ?? this.diaSemana,
      grupoMuscular: grupoMuscular ?? this.grupoMuscular,
      exercicios: exercicios ?? this.exercicios,
      observacao: observacao ?? this.observacao,
    );
  }
}
