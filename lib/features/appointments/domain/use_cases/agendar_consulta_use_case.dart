import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";
import "package:prototype_health_center/features/appointments/domain/repositories/consultas_repository.dart";

/// Caso de uso: confirma um novo agendamento.
class AgendarConsultaUseCase {
  const AgendarConsultaUseCase(this._repository);

  final ConsultasRepository _repository;

  Future<Consulta> call({
    required String postoId,
    required String nomePosto,
    required DateTime dataHora,
  }) => _repository.agendar(
    postoId: postoId,
    nomePosto: nomePosto,
    dataHora: dataHora,
  );
}
