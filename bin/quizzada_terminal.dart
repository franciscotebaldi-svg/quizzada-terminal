import 'dart:io';

import 'package:quizzada_terminal/data/fake_lento_quiz_service.dart';
import 'package:quizzada_terminal/data/fake_quiz_service.dart';
import 'package:quizzada_terminal/data/quiz_service.dart';
import 'package:quizzada_terminal/dificuldade.dart';
import 'package:quizzada_terminal/jogador.dart';
import 'package:quizzada_terminal/partida.dart';
import 'package:quizzada_terminal/pergunta.dart';
import 'package:quizzada_terminal/placar.dart';

Future<void> main() async {
  String nome = '';
  while (nome.isEmpty) {
    stdout.write('Seu nome: ');
    final entrada = stdin.readLineSync()?.trim() ?? '';
    if (entrada.isEmpty) {
      print('O nome não pode ficar vazio.');
    } else {
      nome = entrada;
    }
  }
  stdout.write('Usar servidor lento? (s/n): ');
  final respostaLento = stdin.readLineSync()?.trim().toLowerCase() ?? '';
  final usarLento = respostaLento == 's' || respostaLento == 'sim';
  final QuizService servico = usarLento
      ? FakeLentoQuizService(falhasAntesDeResponder: 1)
      : FakeQuizService(falhasAntesDeResponder: 1);

  final jogadorAtual = Jogador(nome, ehJogadorAtual: true);
  final jogadores = <Jogador>[jogadorAtual];


  print('\nSala aberta. Esperando os outros jogadores...');
  var totalNaSala = 1;
  await for (final eventoSala in servico.jogadoresEntrando()) {
    if (eventoSala.startsWith('-')) {
      final nomeSaiu = eventoSala.substring(1);
      if (totalNaSala > 1) {
        totalNaSala--;
      }
      print('$nomeSaiu saiu ($totalNaSala na sala)');
    } else {
      totalNaSala++;
      print('$eventoSala entrou ($totalNaSala na sala)');
    }
  }

  const maxTentativas = 3;
  List<Pergunta>? todasPerguntas;
  List<Jogador>? jogadoresRanking;
  var tempoSucessoSegundos = 0;

  for (var tentativa = 1; tentativa <= maxTentativas; tentativa++) {
    print('Carregando perguntas e ranking... (tentativa $tentativa)');
    final cronometro = Stopwatch()..start();

    try {
      final perguntasFuture = servico.buscarPerguntas();
      final rankingFuture = servico.buscarRanking();
      await Future.wait<void>([perguntasFuture, rankingFuture]);
      cronometro.stop();
      tempoSucessoSegundos = cronometro.elapsed.inSeconds;
      todasPerguntas = await perguntasFuture;
      jogadoresRanking = await rankingFuture;
      break;
    } on ServidorIndisponivelException catch (e) {
      cronometro.stop();
      print('Erro: ${e.mensagem}');
    }
  }

  if (todasPerguntas == null || jogadoresRanking == null) {
    print(
      'Não foi possível carregar os dados após $maxTentativas tentativas. Encerrando...',
    );
    return;
  }

  print('Carregado em $tempoSucessoSegundos segundos.');

  List<Pergunta> perguntasFiltradas = [];
  while (perguntasFiltradas.isEmpty) {
    print('\nEscolha a dificuldade:');
    print('1 - Só fáceis');
    print('2 - Só difíceis');
    print('3 - Todas');
    stdout.write('Opção: ');
    final opcao = stdin.readLineSync()?.trim() ?? '';

    if (opcao == '1') {
      perguntasFiltradas = todasPerguntas
          .where((p) => p.dificuldade == Dificuldade.facil)
          .toList();
    } else if (opcao == '2') {
      perguntasFiltradas = todasPerguntas
          .where((p) => p.dificuldade == Dificuldade.dificil)
          .toList();
    } else if (opcao == '3') {
      perguntasFiltradas = todasPerguntas;
    } else {
      print('Opção inválida. Escolha 1, 2 ou 3.');
    }
  }

  for (final pergunta in perguntasFiltradas) {
    pergunta.embaralhar();
  }

  Placar? placarEscolhido;
  while (placarEscolhido == null) {
    print('\nEscolha o estilo do placar:');
    print('1 - Placar simples');
    print('2 - Placar com estrelas');
    stdout.write('Opção: ');
    final opcao = stdin.readLineSync()?.trim() ?? '';

    if (opcao == '1') {
      placarEscolhido = PlacarSimples();
    } else if (opcao == '2') {
      placarEscolhido = PlacarEstrelas();
    } else {
      print('Opção inválida. Escolha 1 ou 2.');
    }
  }

  final partida = Partida(
    jogadores: jogadores,
    perguntas: perguntasFiltradas,
    placar: placarEscolhido,
  );

  partida.iniciar();

  final ranking = <Jogador>[jogadorAtual, ...jogadoresRanking];

  ranking.sort((a, b) => b.pontos.compareTo(a.pontos));

  print('\n=== Ranking ===');
  for (var i = 0; i < ranking.length; i++) {
    final item = ranking[i];
    final marcador = item.ehJogadorAtual ? '  ← você' : '';
    print('${i + 1}º ${item.nome}: ${item.pontos} pts$marcador');
  }
}
