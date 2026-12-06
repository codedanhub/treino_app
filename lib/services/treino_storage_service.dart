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

  Future<List<Treino>> carregarTreinos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texto = prefs.getString(_chaveTreinos);
      if (texto == null) return []; // primeira vez: ainda não tem nada salvo

      final lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((item) => Treino.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw StorageException('Não foi possível carregar os treinos: $e');
    }
  }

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
    } catch (e) {
      throw StorageException('Não foi possível salvar os treinos: $e');
    }
  }

  // ------------------------------------------------------------ Sessões

  Future<List<SessaoTreino>> carregarSessoes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texto = prefs.getString(_chaveSessoes);
      if (texto == null) return [];

      final lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((item) => SessaoTreino.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw StorageException('Não foi possível carregar o histórico: $e');
    }
  }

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
    } catch (e) {
      throw StorageException('Não foi possível salvar o histórico: $e');
    }
  }
}
