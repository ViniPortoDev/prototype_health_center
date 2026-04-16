import "package:equatable/equatable.dart";

enum ExameStatus { disponivel, pendente }

class Exame extends Equatable {
  const Exame({
    required this.id,
    required this.nome,
    required this.data,
    required this.status,
    this.resultado,
  });

  final String id;
  final String nome;
  final DateTime data;
  final ExameStatus status;

  /// Texto do laudo quando disponível.
  final String? resultado;

  @override
  List<Object?> get props => [id, nome, data, status, resultado];
}
