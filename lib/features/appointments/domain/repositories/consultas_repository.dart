import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";

abstract class ConsultasRepository {
  Future<List<Consulta>> listarConsultas();

  Future<Consulta> agendar({
    required String postoId,
    required String nomePosto,
    required DateTime dataHora,
  });
}
