import "package:prototype_health_center/features/auth/domain/entities/gov_user.dart";
import "package:prototype_health_center/features/auth/domain/repositories/gov_user_repository.dart";

class GetCurrentGovUserUseCase {
  const GetCurrentGovUserUseCase(this._repository);

  final GovUserRepository _repository;

  GovUser? call() => _repository.getCurrentUser();
}
