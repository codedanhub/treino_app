/// Escreve uma quantidade com a palavra no singular ou no plural.
///
/// Ex: contar(1, 'treino', 'treinos') -> "1 treino"
///     contar(3, 'treino', 'treinos') -> "3 treinos"
///
/// Fica num lugar só para todas as telas escreverem do mesmo jeito.
String contar(int quantidade, String singular, String plural) =>
    '$quantidade ${quantidade == 1 ? singular : plural}';
