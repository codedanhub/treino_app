import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Campo de texto só para números, com valor mínimo e máximo.
///
/// Junta em um widget o que se repetia em todo campo numérico: teclado
/// numérico, bloqueio de letras e a validação de faixa. Assim séries,
/// repetições, carga e descanso usam a mesma regra e as mesmas mensagens.
class CampoNumerico extends StatelessWidget {
  final TextEditingController controller;
  final String rotulo;
  final String? sufixo;
  final num minimo;
  final num? maximo;

  /// Se false, o campo pode ficar vazio (ex: carga em exercício sem peso).
  final bool obrigatorio;

  /// Se true, aceita casas decimais (ex: 42,5 kg). Senão, só inteiros.
  final bool decimal;

  const CampoNumerico({
    super.key,
    required this.controller,
    required this.rotulo,
    this.sufixo,
    this.minimo = 0,
    this.maximo,
    this.obrigatorio = true,
    this.decimal = false,
  });

  /// Converte o texto em número, aceitando vírgula ou ponto ("42,5" e "42.5").
  /// Devolve null se o texto estiver vazio ou não for um número.
  static num? converter(String? texto, {bool decimal = false}) {
    final limpo = (texto ?? '').trim().replaceAll(',', '.');
    if (limpo.isEmpty) return null;
    return decimal ? double.tryParse(limpo) : int.tryParse(limpo);
  }

  /// A regra de validação fica em um método estático (que não depende da
  /// tela) para poder ser testada sozinha nos testes de unidade.
  /// Devolve a mensagem de erro, ou null se o valor estiver certo.
  static String? validar(
    String? texto, {
    num minimo = 0,
    num? maximo,
    bool obrigatorio = true,
    bool decimal = false,
  }) {
    if ((texto ?? '').trim().isEmpty) {
      return obrigatorio ? 'Campo obrigatório' : null;
    }

    final valor = converter(texto, decimal: decimal);
    if (valor == null) {
      return decimal ? 'Número inválido' : 'Use um número inteiro';
    }
    if (maximo != null && (valor < minimo || valor > maximo)) {
      return 'Entre $minimo e $maximo';
    }
    if (valor < minimo) return 'Mínimo $minimo';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: rotulo,
        suffixText: sufixo,
        // Deixa a mensagem de erro quebrar em 2 linhas em campos estreitos.
        errorMaxLines: 2,
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      // Impede digitar letras; o validator ainda confere a faixa de valores.
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
        ),
      ],
      validator: (texto) => validar(
        texto,
        minimo: minimo,
        maximo: maximo,
        obrigatorio: obrigatorio,
        decimal: decimal,
      ),
    );
  }
}
