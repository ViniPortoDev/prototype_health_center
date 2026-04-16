import "package:prototype_health_center/features/auth/domain/entities/gov_user.dart";

abstract class GovUserRepository {
  GovUser? getCurrentUser();

  Future<GovUser> loginWithGovMock();
}
