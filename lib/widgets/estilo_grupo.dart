import 'package:material_ui/material_ui.dart';

import '../services/grupos_musculares.dart';

/// Ícone e cor de cada categoria de grupo muscular. Os mesmos valores são
/// usados nos cartões de treino e no gráfico de grupos, para o usuário
/// reconhecer o grupo pela cor em qualquer tela.
class EstiloGrupo {
  final IconData icone;
  final Color cor;

  const EstiloGrupo(this.icone, this.cor);

  static const _estilos = {
    'Peito': EstiloGrupo(Icons.fitness_center, Color(0xFFFF6B6B)),
    'Costas': EstiloGrupo(Icons.rowing, Color(0xFF4D96FF)),
    'Pernas': EstiloGrupo(Icons.directions_walk, Color(0xFFFFC145)),
    'Ombros': EstiloGrupo(Icons.sports_gymnastics, Color(0xFFB983FF)),
    'Braços': EstiloGrupo(Icons.sports_mma, Color(0xFF2EC4B6)),
    'Abdômen': EstiloGrupo(Icons.self_improvement, Color(0xFFF15BB5)),
    'Cardio': EstiloGrupo(Icons.monitor_heart, Color(0xFF00D1FF)),
    'Outros': EstiloGrupo(Icons.bolt, Color(0xFF9AA0A6)),
  };

  /// Estilo de uma categoria já conhecida ("Peito", "Costas"...).
  static EstiloGrupo daCategoria(String categoria) =>
      _estilos[categoria] ?? _estilos['Outros']!;

  /// Estilo a partir do texto livre digitado no treino.
  static EstiloGrupo doGrupo(String grupo) =>
      daCategoria(categoriaDoGrupo(grupo));
}
