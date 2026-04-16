import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";
import "package:prototype_health_center/features/appointments/domain/repositories/consultas_repository.dart";

/// Caso de uso: lista consultas do cidadão.
class ListarConsultasUseCase {
  const ListarConsultasUseCase(this._repository);

  final ConsultasRepository _repository;

  Future<List<Consulta>> call() => _repository.listarConsultas();
}
