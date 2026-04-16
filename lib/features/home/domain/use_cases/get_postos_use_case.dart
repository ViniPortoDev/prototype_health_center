import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/domain/repositories/postos_repository.dart";

/// Caso de uso da camada de domínio: obtém postos próximos para o mapa e listas.
class GetPostosUseCase {
  const GetPostosUseCase(this._repository);

  final PostosRepository _repository;

  Future<List<PostoSaude>> call() => _repository.listarPostos();
}
