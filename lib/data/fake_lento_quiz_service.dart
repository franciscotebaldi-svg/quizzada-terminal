import 'dart:async';

import '../jogador.dart';
import '../pergunta.dart';
import 'fake_quiz_service.dart';

class FakeLentoQuizService extends FakeQuizService {
  FakeLentoQuizService({super.falhasAntesDeResponder = 1});

  @override
  Future<List<Pergunta>> buscarPerguntas() async {
    await Future<void>.delayed(const Duration(seconds: 4));
    return super.buscarPerguntas();
  }

  @override
  Future<List<Jogador>> buscarRanking() async {
    await Future<void>.delayed(const Duration(seconds: 6));
    return super.buscarRanking();
  }

  @override
  Stream<String> jogadoresEntrando() async* {
    await Future<void>.delayed(const Duration(seconds: 2));
    yield 'Bia';

    await Future<void>.delayed(const Duration(seconds: 2));
    yield 'Caio';

    await Future<void>.delayed(const Duration(seconds: 2));
    yield '-Caio';

    await Future<void>.delayed(const Duration(seconds: 2));
    yield 'Duda';
  }
}
