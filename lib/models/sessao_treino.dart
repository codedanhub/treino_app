/// Registro de que um treino foi feito em uma data.
///
/// Fica separado do Treino porque o Treino é o "plano" (o que fazer) e a
/// SessaoTreino é o "histórico" (quando foi feito). É a partir das sessões
/// que os gráficos vão ser montados.
class SessaoTreino {
  final String id;

  /// Id do Treino que foi realizado.
  final String treinoId;

  final DateTime data;

  const SessaoTreino({
    required this.id,
    required this.treinoId,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'treinoId': treinoId,
      // JSON não tem tipo data, então salvamos como texto no formato ISO 8601
      // (ex: "2026-12-05T18:30:00.000").
      'data': data.toIso8601String(),
    };
  }

  factory SessaoTreino.fromMap(Map<String, dynamic> map) {
    return SessaoTreino(
      id: map['id'] as String,
      treinoId: map['treinoId'] as String,
      data: DateTime.parse(map['data'] as String),
    );
  }
}
