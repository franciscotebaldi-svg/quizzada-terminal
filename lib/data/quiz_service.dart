import '../pergunta.dart';
import '../jogador.dart';

abstract class QuizService {
  Future<List<Pergunta>> buscarPerguntas();

  Future<List<Jogador>> buscarRanking();

  Stream<String> jogadoresEntrando();
}

class ServidorIndisponivelException implements Exception {
  final String mensagem;

  ServidorIndisponivelException([
    this.mensagem = 'O servidor não respondeu.',
  ]);

  @override
  String toString() => mensagem;
}