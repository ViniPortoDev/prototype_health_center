import "package:prototype_health_center/core/mock/mock_delay.dart";
import "package:prototype_health_center/features/home/data/datasources/postos_local_datasource.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/domain/repositories/postos_repository.dart";

class PostosRepositoryImpl implements PostosRepository {
  PostosRepositoryImpl(this._local);

  final PostosLocalDataSource _local;

  @override
  Future<List<PostoSaude>> listarPostos() async {
    await mockNetworkDelay();
    return _local.fetchPostos();
  }
}
