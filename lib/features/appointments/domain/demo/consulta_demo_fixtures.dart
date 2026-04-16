import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";

/// Consulta inicial de exemplo (posto `ubs-1`) — reutilizada no perfil.
abstract final class ConsultaDemoFixtures {
  static final Consulta consultaPreAgendada = Consulta(
    id: "agenda-consulta-paranaiba",
    postoId: "ubs-1",
    nomePosto: "UBS Centro — PSF I",
    dataHora: DateTime(2026, 4, 10, 9, 0),
    status: ConsultaStatus.agendada,
  );

  static List<Consulta> listaInicialMutavel() =>
      List<Consulta>.from([consultaPreAgendada]);
}
