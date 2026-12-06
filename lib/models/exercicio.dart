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
  ///
  /// Os dados salvos podem vir incompletos (versão antiga do app, arquivo
  /// mexido). Sem o id não dá para identificar o exercício, então lançamos
  /// FormatException e quem chamou descarta só este item. Os outros campos
  /// recebem um valor padrão em vez de travar o app.
  factory Exercicio.fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Exercício sem id');
    }
    return Exercicio(
      id: id,
      nome: map['nome'] as String? ?? 'Sem nome',
      // "as num?" aceita 4 e 4.0; se faltar, usa 1.
      series: (map['series'] as num?)?.toInt() ?? 1,
      repeticoes: (map['repeticoes'] as num?)?.toInt() ?? 1,
      cargaKg: (map['cargaKg'] as num?)?.toDouble(),
      descansoSeg: (map['descansoSeg'] as num?)?.toInt(),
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
