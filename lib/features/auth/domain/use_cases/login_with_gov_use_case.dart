import "package:prototype_health_center/features/auth/domain/entities/gov_user.dart";
import "package:prototype_health_center/features/auth/domain/repositories/gov_user_repository.dart";

class LoginWithGovUseCase {
  const LoginWithGovUseCase(this._repository);

  final GovUserRepository _repository;

  Future<GovUser> call() => _repository.loginWithGovMock();
}
