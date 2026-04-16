/// Atraso opcional para simular resposta de rede (desenvolvimento).
Future<void> mockNetworkDelay({
  Duration delay = const Duration(milliseconds: 550),
}) => Future<void>.delayed(delay);
