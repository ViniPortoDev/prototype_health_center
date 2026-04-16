import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";

abstract class PostosRepository {
  Future<List<PostoSaude>> listarPostos();
}
