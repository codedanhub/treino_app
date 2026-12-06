import '../models/treino.dart';

/// Tira acentos e deixa minúsculo, para que buscar "triceps" encontre
/// "Tríceps" e "PEITO" encontre "peito".
String normalizarTexto(String texto) {
  const comAcento = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const semAcento = 'aaaaaeeeeiiiiooooouuuuc';
  final minusculo = texto.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final letra in minusculo.split('')) {
    final posicao = comAcento.indexOf(letra);
    buffer.write(posicao == -1 ? letra : semAcento[posicao]);
  }
  return buffer.toString();
}

/// Aplica a busca e o filtro de dia na lista de treinos.
///
/// - [busca]: procura no nome do treino e no grupo muscular.
/// - [diaSemana]: se não for null, mostra só os treinos daquele dia.
///
/// Fica separado da tela (função pura: recebe a lista e devolve outra, sem
/// mexer em nada) para poder ser testado sem abrir o app.
List<Treino> filtrarTreinos(
  List<Treino> treinos, {
  String busca = '',
  int? diaSemana,
}) {
  final termo = normalizarTexto(busca);

  final resultado = treinos.where((treino) {
    final bateDia = diaSemana == null || treino.diaSemana == diaSemana;
    final bateBusca =
        termo.isEmpty ||
        normalizarTexto(treino.nome).contains(termo) ||
        normalizarTexto(treino.grupoMuscular).contains(termo);
    return bateDia && bateBusca;
  }).toList();

  // Ordena pela semana (segunda primeiro). Quando dois treinos caem no
  // mesmo dia, desempata pelo nome, para a ordem não mudar aleatoriamente.
  resultado.sort((a, b) {
    final porDia = a.diaSemana.compareTo(b.diaSemana);
    if (porDia != 0) return porDia;
    return normalizarTexto(a.nome).compareTo(normalizarTexto(b.nome));
  });

  return resultado;
}
