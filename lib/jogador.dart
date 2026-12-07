class Jogador {
  final String nome;
  int pontos = 0;
  int acertos = 0;
  final bool ehJogadorAtual;

  Jogador(
    this.nome, {
    this.ehJogadorAtual = false,
  });

  factory Jogador.fromMap(Map<String, dynamic> mapa) {
    final jogador = Jogador(
      mapa['nome'] as String,
      ehJogadorAtual: mapa['ehJogadorAtual'] as bool? ?? false,
    );
    jogador.pontos = mapa['pontos'] as int? ?? 0;
    jogador.acertos = mapa['acertos'] as int? ?? 0;
    return jogador;
  }
}