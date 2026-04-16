import "package:prototype_health_center/features/exams/domain/entities/exame.dart";

abstract class ExamesRepository {
  Future<List<Exame>> listarExames();
}
