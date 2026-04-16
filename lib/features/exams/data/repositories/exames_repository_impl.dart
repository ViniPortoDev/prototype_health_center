import "package:prototype_health_center/core/mock/mock_delay.dart";
import "package:prototype_health_center/features/exams/domain/entities/exame.dart";
import "package:prototype_health_center/features/exams/domain/repositories/exames_repository.dart";

class ExamesRepositoryImpl implements ExamesRepository {
  static final List<Exame> _mock = [
    Exame(
      id: "ex-1",
      nome: "Hemograma completo",
      data: DateTime(2026, 3, 18),
      status: ExameStatus.disponivel,
      resultado:
          "Resultado dentro dos padrões de referência.\n"
          "Hemoglobina: 14,2 g/dL\n"
          "Leucócitos: 6.800/mm³\n"
          "Plaquetas: 250.000/mm³\n"
          "\nObservação: manter acompanhamento de rotina na UBS.",
    ),
    Exame(
      id: "ex-2",
      nome: "Glicemia de jejum",
      data: DateTime(2026, 3, 25),
      status: ExameStatus.disponivel,
      resultado:
          "Glicemia: 98 mg/dL (jejum)\n"
          "Sugestão: hidratação e dieta equilibrada conforme orientação nutricional.",
    ),
    Exame(
      id: "ex-3",
      nome: "Ultrassom abdominal",
      data: DateTime(2026, 4, 2),
      status: ExameStatus.pendente,
      resultado: null,
    ),
  ];

  @override
  Future<List<Exame>> listarExames() async {
    await mockNetworkDelay(delay: const Duration(milliseconds: 450));
    return List.unmodifiable(_mock);
  }
}
