import 'package:material_ui/material_ui.dart';

/// Identidade visual do app: fundo escuro com destaque em verde-limão e
/// laranja. Fica tudo aqui para que as telas não tenham cores "soltas":
/// elas usam Theme.of(context) ou as constantes de [CoresApp].
class CoresApp {
  static const limao = Color(0xFFC6F432);
  static const laranja = Color(0xFFFF8A3D);

  static const fundo = Color(0xFF0E1013);
  static const superficie = Color(0xFF171A1F);
  static const superficieAlta = Color(0xFF22262D);

  /// Degradê da marca, usado no cartão "Treino de hoje" e nas barras.
  static const degrade = LinearGradient(
    colors: [limao, laranja],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData criarTema() {
  // Partimos de um esquema gerado pela cor limão e ajustamos as principais
  // cores à mão, para garantir o contraste no fundo escuro.
  final cores =
      ColorScheme.fromSeed(
        seedColor: CoresApp.limao,
        brightness: Brightness.dark,
      ).copyWith(
        primary: CoresApp.limao,
        onPrimary: Colors.black,
        secondary: CoresApp.laranja,
        onSecondary: Colors.black,
        tertiary: CoresApp.laranja,
        surface: CoresApp.fundo,
        surfaceContainerLow: CoresApp.superficie,
        surfaceContainer: CoresApp.superficie,
        surfaceContainerHigh: CoresApp.superficieAlta,
        surfaceContainerHighest: CoresApp.superficieAlta,
      );

  final arredondado = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  return ThemeData(
    colorScheme: cores,
    scaffoldBackgroundColor: CoresApp.fundo,
    appBarTheme: const AppBarTheme(
      backgroundColor: CoresApp.fundo,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: CoresApp.superficie,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
    ),
    // Campos preenchidos, sem borda, arredondados. A borda só aparece
    // ao focar (limão) ou quando há erro (vermelho).
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CoresApp.superficieAlta,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: CoresApp.limao, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cores.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cores.error, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Altura confortável para o dedo. (A largura fica livre: os botões
        // do rodapé já ocupam a linha toda, e os dos diálogos ficam do
        // tamanho do texto.)
        minimumSize: const Size(64, 52),
        shape: arredondado,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: arredondado),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: CoresApp.limao,
      foregroundColor: Colors.black,
      shape: arredondado,
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: CoresApp.superficieAlta,
      selectedColor: CoresApp.limao,
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.w700,
      ),
      checkmarkColor: Colors.black,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: CoresApp.superficieAlta,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: arredondado,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: CoresApp.superficie,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dividerTheme: const DividerThemeData(color: CoresApp.superficieAlta),
  );
}
