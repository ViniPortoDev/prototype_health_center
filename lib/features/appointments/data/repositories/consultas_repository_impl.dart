import "package:prototype_health_center/core/mock/mock_delay.dart";
import "package:prototype_health_center/features/appointments/domain/demo/consulta_demo_fixtures.dart";
import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";
import "package:prototype_health_center/features/appointments/domain/repositories/consultas_repository.dart";

/// Repositório em memória; substituir por implementação que chama API.
class ConsultasRepositoryImpl implements ConsultasRepository {
  ConsultasRepositoryImpl()
    : _consultas = ConsultaDemoFixtures.listaInicialMutavel();

  final List<Consulta> _consultas;

  @override
  Future<List<Consulta>> listarConsultas() async {
    await mockNetworkDelay(delay: const Duration(milliseconds: 400));
    return List.unmodifiable(_consultas);
  }

  @override
  Future<Consulta> agendar({
    required String postoId,
    required String nomePosto,
    required DateTime dataHora,
  }) async {
    await mockNetworkDelay(delay: const Duration(milliseconds: 700));
    final c = Consulta(
      id: "c-${DateTime.now().microsecondsSinceEpoch}",
      postoId: postoId,
      nomePosto: nomePosto,
      dataHora: dataHora,
      status: ConsultaStatus.agendada,
    );
    _consultas.insert(0, c);
    return c;
  }
}
