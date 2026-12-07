import 'dart:async';

import '../jogador.dart';
import '../pergunta.dart';
import 'quiz_service.dart';

class FakeQuizService implements QuizService {
  final int falhasAntesDeResponder;
  int _tentativasRealizadas = 0;

  FakeQuizService({this.falhasAntesDeResponder = 1});

  static final List<Map<String, dynamic>> _perguntasBase = [
    {
      'texto':
          'Qual palavra-chave cria uma variável que só pode receber valor uma única vez?',
      'alternativas': ['var', 'final', 'dynamic', 'late'],
      'respostaCorreta': 1,
      'dificuldade': 'facil',
    },
    {
      'texto':
          'Qual tipo de dado usamos em Dart para guardar números sem casas decimais?',
      'alternativas': ['double', 'num', 'int', 'String'],
      'respostaCorreta': 2,
      'dificuldade': 'facil',
    },
    {
      'texto':
          'Qual operador fornece um valor padrão caso a expressão à esquerda seja null?',
      'alternativas': ['?.', '??', '==', '&&'],
      'respostaCorreta': 1,
      'dificuldade': 'media',
    },
    {
      'texto':
          'Qual método reduz uma lista a um único valor acumulando cada elemento?',
      'alternativas': ['map', 'where', 'forEach', 'fold'],
      'respostaCorreta': 3,
      'dificuldade': 'media',
    },
    {
      'texto':
          'Qual estrutura de decisão garante que todos os casos de um enum sejam cobertos?',
      'alternativas': ['if', 'while', 'switch', 'for'],
      'respostaCorreta': 2,
      'dificuldade': 'dificil',
    },
  ];

  static final List<Map<String, dynamic>> _rankingBase = [
    {'nome': 'Bia', 'pontos': 90},
    {'nome': 'Caio', 'pontos': 60},
    {'nome': 'Duda', 'pontos': 30},
  ];

  @override
  Future<List<Pergunta>> buscarPerguntas() async {
    await Future<void>.delayed(const Duration(seconds: 2));

    _tentativasRealizadas++;
    if (_tentativasRealizadas <= falhasAntesDeResponder) {
      throw ServidorIndisponivelException('O servidor não respondeu.');
    }

    return _perguntasBase
        .map((mapa) => Pergunta.fromMap(mapa))
        .toList();
  }

  @override
  Future<List<Jogador>> buscarRanking() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    return _rankingBase
        .map((mapa) => Jogador.fromMap(mapa))
        .toList();
  }

  @override
  Stream<String> jogadoresEntrando() async* {
    await Future<void>.delayed(const Duration(seconds: 1));
    yield 'Bia';

    await Future<void>.delayed(const Duration(seconds: 1));
    yield 'Caio';

    await Future<void>.delayed(const Duration(seconds: 1));
    yield '-Caio';

    await Future<void>.delayed(const Duration(seconds: 1));
    yield 'Duda';
  }
}