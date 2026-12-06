import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/sessao_treino.dart';
import '../models/treino.dart';

/// Erro lançado quando algo dá errado ao ler ou salvar os dados.
/// As telas podem capturar e mostrar a [mensagem] para o usuário.
class StorageException implements Exception {
  final String mensagem;
  StorageException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Salva e carrega os treinos e as sessões no próprio celular.
///
/// Usamos o shared_preferences, que guarda pares chave/valor de forma
/// permanente (continua lá depois de fechar o app). Ele só aceita tipos
/// simples, então convertemos as listas de objetos em texto JSON com
/// jsonEncode e lemos de volta com jsonDecode.
class TreinoStorageService {
  static const String _chaveTreinos = 'treinos';
  static const String _chaveSessoes = 'sessoes';

  /// Gera um id único a partir da data/hora atual em microssegundos.
  /// É suficiente para um app local, sem precisar de outro pacote.
  static String gerarId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ------------------------------------------------------------ Treinos

  /// Lê uma lista salva na [chave], convertendo cada item com [converter].
  ///
  /// Serve para treinos e sessões, que são lidos do mesmo jeito:
  /// - nada salvo ou texto vazio: lista vazia (primeira vez no app);
  /// - texto que não é uma lista JSON: StorageException com mensagem clara
  ///   (os dados não são apagados, para não perder nada sem querer);
  /// - um item estragado no meio: só ele é pulado, os outros carregam.
  Future<List<T>> _lerLista<T>(
    String chave,
    T Function(Map<String, dynamic>) converter,
    String descricao,
  ) async {
    final String? texto;
    try {
      final prefs = await SharedPreferences.getInstance();
      texto = prefs.getString(chave);
    } catch (_) {
      throw StorageException('Não foi possível acessar $descricao.');
    }
    if (texto == null || texto.trim().isEmpty) return [];

    final Object? dados;
    try {
      dados = jsonDecode(texto);
    } on FormatException {
      throw StorageException(
        'Não foi possível ler $descricao: os dados estão corrompidos.',
      );
    }
    if (dados is! List) {
      throw StorageException(
        'Não foi possível ler $descricao: formato inesperado.',
      );
    }

    final resultado = <T>[];
    for (final item in dados) {
      try {
        resultado.add(converter(item as Map<String, dynamic>));
      } catch (_) {
        // Item ilegível (sem id, tipo errado...): ignora só ele. Ele some
        // de vez no próximo salvamento, o que é aceitável porque já não
        // dava para usá-lo.
      }
    }
    return resultado;
  }

  Future<List<Treino>> carregarTreinos() =>
      _lerLista(_chaveTreinos, Treino.fromMap, 'os treinos salvos');

  Future<void> adicionarTreino(Treino treino) async {
    final treinos = await carregarTreinos();
    treinos.add(treino);
    await _salvarTreinos(treinos);
  }

  Future<void> atualizarTreino(Treino treinoAtualizado) async {
    final treinos = await carregarTreinos();
    final indice = treinos.indexWhere((t) => t.id == treinoAtualizado.id);
    if (indice == -1) {
      throw StorageException('Treino não encontrado para atualizar.');
    }
    treinos[indice] = treinoAtualizado;
    await _salvarTreinos(treinos);
  }

  Future<void> excluirTreino(String id) async {
    final treinos = await carregarTreinos();
    treinos.removeWhere((t) => t.id == id);
    await _salvarTreinos(treinos);

    // Remove também as sessões desse treino, para não ficar histórico
    // apontando para um treino que não existe mais.
    final sessoes = await carregarSessoes();
    sessoes.removeWhere((s) => s.treinoId == id);
    await _salvarSessoes(sessoes);
  }

  Future<void> _salvarTreinos(List<Treino> treinos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texto = jsonEncode(treinos.map((t) => t.toMap()).toList());
      await prefs.setString(_chaveTreinos, texto);
    } catch (_) {
      throw StorageException(
        'Não foi possível salvar os treinos. Tente novamente.',
      );
    }
  }

  // ------------------------------------------------------------ Sessões

  Future<List<SessaoTreino>> carregarSessoes() =>
      _lerLista(_chaveSessoes, SessaoTreino.fromMap, 'o histórico salvo');

  /// Registra que o treino [treinoId] foi feito na [data] (padrão: agora).
  Future<SessaoTreino> registrarSessao(
    String treinoId, {
    DateTime? data,
  }) async {
    final sessao = SessaoTreino(
      id: gerarId(),
      treinoId: treinoId,
      data: data ?? DateTime.now(),
    );
    final sessoes = await carregarSessoes();
    sessoes.add(sessao);
    await _salvarSessoes(sessoes);
    return sessao;
  }

  Future<void> _salvarSessoes(List<SessaoTreino> sessoes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texto = jsonEncode(sessoes.map((s) => s.toMap()).toList());
      await prefs.setString(_chaveSessoes, texto);
    } catch (_) {
      throw StorageException(
        'Não foi possível salvar o histórico. Tente novamente.',
      );
    }
  }
}
