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

  /// Aqui todos os campos são indispensáveis (uma sessão sem data ou sem
  /// treino não serve para o histórico). Se faltar algum, lança
  /// FormatException e o serviço descarta só esta sessão.
  factory SessaoTreino.fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    final treinoId = map['treinoId'];
    final data = DateTime.tryParse(map['data'] as String? ?? '');
    if (id is! String || treinoId is! String || data == null) {
      throw const FormatException('Sessão incompleta');
    }
    return SessaoTreino(id: id, treinoId: treinoId, data: data);
  }
}
