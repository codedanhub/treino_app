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

  /// Lê o treino do Map salvo, tolerando dados incompletos: só o id é
  /// indispensável (sem ele, FormatException e o item é descartado). Um
  /// exercício estragado é pulado sem perder o treino inteiro.
  factory Treino.fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Treino sem id');
    }

    final listaExercicios = <Exercicio>[];
    final brutos = map['exercicios'];
    if (brutos is List) {
      for (final item in brutos) {
        try {
          listaExercicios.add(Exercicio.fromMap(item as Map<String, dynamic>));
        } catch (_) {
          // Exercício ilegível: ignora só ele.
        }
      }
    }

    // Dia fora de 1..7 quebraria o diasDaSemana[diaSemana]; usa segunda.
    final dia = (map['diaSemana'] as num?)?.toInt() ?? 1;

    return Treino(
      id: id,
      nome: map['nome'] as String? ?? 'Sem nome',
      diaSemana: (dia >= 1 && dia <= 7) ? dia : 1,
      grupoMuscular: map['grupoMuscular'] as String? ?? 'Não informado',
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
