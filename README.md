# Quizzada de Terminal — V2

Projeto de um jogo de perguntas e respostas (quiz) feito em **Dart** que roda direto no terminal, evoluído da V1 com simulação de servidor (`QuizService`), sala de espera com `Stream`, carregamento paralelo de perguntas e ranking com `Future.wait`, novas tentativas em caso de falha e ranking final.

## Como o jogo funciona

1. **Entrada e sala de espera:** Primeiro, o programa pede o seu nome e abre a sala, mostrando quem entra e quem sai (como `'-Caio'`) com a contagem atualizada de jogadores na sala.
2. **Carregamento com novas tentativas:** Busca perguntas e ranking juntos usando `Future.wait`, exibindo `"Carregando..."` e o tempo da tentativa bem-sucedida com `Stopwatch`. Se o servidor falhar, tenta até 3 vezes e encerra sem erro não tratado caso todas falhem.
3. **Filtro por dificuldade:** Antes de começar, você escolhe se quer jogar apenas com perguntas fáceis, apenas difíceis ou com todas (usando `where`).
4. **Escolha do placar:** Você também escolhe como quer ver o resultado final: no formato **simples** ou **com estrelas**.
5. **Rodada de perguntas, tempo e embaralhamento:** Em cada questão, as alternativas são embaralhadas (`shuffle`) e há limite de 15 segundos medido com `Stopwatch` para a resposta valer pontos.
6. **Pontuação por nível:**
  - **Fácil:** 10 pontos
  - **Média:** 20 pontos
  - **Difícil:** 30 pontos
7. **Validação de respostas:** Você pode digitar a letra (`A`, `B`, `C` ou `D`) tanto em minúsculo quanto em maiúsculo. Se digitar vazio, mais de uma letra ou uma opção inválida, o programa mostra um aviso sem travar e pede a resposta novamente.
8. **Placar e ranking final:** Ao fim da partida, é exibido o placar da rodada e, em seguida, o ranking geral juntando você aos jogadores anteriores, ordenado do maior para o menor (`sort`) e marcando a sua linha.

## O que tem em cada arquivo

- `bin/quizzada_terminal.dart`: Onde o programa começa (`main`), pede o nome do jogador, acompanha a sala, carrega perguntas e ranking com tentativas, filtra dificuldades, inicia a partida e exibe o ranking final.
- `lib/data/quiz_service.dart`: A classe abstrata `QuizService` e a exceção `ServidorIndisponivelException`.
- `lib/data/fake_quiz_service.dart`: A implementação `FakeQuizService` com as perguntas, atrasos simulados, falhas configuráveis e stream da sala.
- `lib/data/fake_lento_quiz_service.dart`: A implementação `FakeLentoQuizService` com tempos maiores, podendo ser escolhida no início sem alterar o restante do código.
- `lib/dificuldade.dart`: O `enum` com as dificuldades e os pontos de cada uma.
- `lib/pergunta.dart`: A classe `Pergunta` com o construtor `fromMap` e o método `embaralhar()` que mistura as opções sem perder o índice da resposta certa.
- `lib/jogador.dart`: A classe `Jogador` que guarda o nome, os pontos, os acertos, a marcação do jogador atual e o construtor `fromMap`.
- `lib/placar.dart`: A classe abstrata `Placar` e suas duas implementações (`PlacarSimples` e `PlacarEstrelas`).
- `lib/partida.dart`: A classe `Partida` (e a exceção personalizada `RespostaInvalidaException`) que gerencia as rodadas, o limite de 15 segundos com `Stopwatch`, a validação das respostas, o cálculo de pontos com `fold` e a ordenação com `sort`.

## Como rodar

Com o Dart instalado na máquina, abra o terminal na pasta do projeto e rode:

```bash
dart run