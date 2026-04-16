import "package:equatable/equatable.dart";

enum ConsultaStatus { agendada, cancelada, realizada }

class Consulta extends Equatable {
  const Consulta({
    required this.id,
    required this.postoId,
    required this.nomePosto,
    required this.dataHora,
    required this.status,
  });

  final String id;
  final String postoId;
  final String nomePosto;
  final DateTime dataHora;
  final ConsultaStatus status;

  @override
  List<Object?> get props => [id, postoId, nomePosto, dataHora, status];
}
