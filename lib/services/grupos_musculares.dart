import 'filtro_treinos.dart';

/// O usuário digita o grupo livremente ("Peito e tríceps", "costas/bíceps"),
/// e a gente encaixa numa categoria fixa para dar cor, ícone e somar no
/// gráfico de grupos. Se nenhuma palavra bater, a categoria é "Outros".
///
/// Palavras (sem acento, minúsculas) que indicam cada categoria.
const _palavrasPorCategoria = {
  'Peito': ['peito', 'peitoral', 'supino'],
  'Costas': ['costa', 'dorsal', 'lombar', 'remada'],
  'Pernas': [
    'perna',
    'quadricep',
    'gluteo',
    'posterior',
    'panturrilha',
    'coxa',
    'agachamento',
  ],
  'Ombros': ['ombro', 'deltoide', 'trapezio'],
  'Braços': ['braco', 'bicep', 'tricep', 'antebraco'],
  'Abdômen': ['abdomen', 'abdominal', 'core', 'prancha'],
  'Cardio': ['cardio', 'corrida', 'bike', 'esteira', 'aerobico', 'hiit'],
};

/// Descobre a categoria de um texto de grupo muscular.
///
/// Quando o texto cita mais de um grupo ("Peito e tríceps"), vale o que
/// aparece primeiro, que costuma ser o principal do treino.
String categoriaDoGrupo(String grupo) {
  final texto = normalizarTexto(grupo);
  String melhor = 'Outros';
  int melhorPosicao = texto.length + 1;

  _palavrasPorCategoria.forEach((categoria, palavras) {
    for (final palavra in palavras) {
      final posicao = texto.indexOf(palavra);
      if (posicao != -1 && posicao < melhorPosicao) {
        melhorPosicao = posicao;
        melhor = categoria;
      }
    }
  });
  return melhor;
}
