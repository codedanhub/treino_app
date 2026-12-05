/// Um exercício dentro de um treino (ex: "Supino reto", 4 x 10, 40 kg).
class Exercicio {
  final String id;
  final String nome;
  final int series;
  final int repeticoes;

  /// Carga em kg. É opcional (null) porque alguns exercícios não usam peso,
  /// como flexão ou prancha.
  final double? cargaKg;

  /// Tempo de descanso entre as séries, em segundos. Também opcional.
  final int? descansoSeg;

  const Exercicio({
    required this.id,
    required this.nome,
    required this.series,
    required this.repeticoes,
    this.cargaKg,
    this.descansoSeg,
  });

  /// Converte o objeto em Map, que depois vira JSON para ser salvo.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'series': series,
      'repeticoes': repeticoes,
      'cargaKg': cargaKg,
      'descansoSeg': descansoSeg,
    };
  }

  /// Cria o objeto de volta a partir do Map lido do armazenamento.
  factory Exercicio.fromMap(Map<String, dynamic> map) {
    return Exercicio(
      id: map['id'] as String,
      nome: map['nome'] as String,
      series: map['series'] as int,
      repeticoes: map['repeticoes'] as int,
      // "as num?" aceita tanto 40 quanto 40.5 vindos do JSON.
      cargaKg: (map['cargaKg'] as num?)?.toDouble(),
      descansoSeg: map['descansoSeg'] as int?,
    );
  }

  /// Cria uma cópia alterando só alguns campos (útil na tela de edição).
  Exercicio copyWith({
    String? nome,
    int? series,
    int? repeticoes,
    double? cargaKg,
    int? descansoSeg,
  }) {
    return Exercicio(
      id: id,
      nome: nome ?? this.nome,
      series: series ?? this.series,
      repeticoes: repeticoes ?? this.repeticoes,
      cargaKg: cargaKg ?? this.cargaKg,
      descansoSeg: descansoSeg ?? this.descansoSeg,
    );
  }
}
