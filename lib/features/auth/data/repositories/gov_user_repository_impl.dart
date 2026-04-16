import "package:prototype_health_center/core/mock/mock_delay.dart";
import "package:prototype_health_center/features/auth/domain/entities/gov_user.dart";
import "package:prototype_health_center/features/auth/domain/repositories/gov_user_repository.dart";

class GovUserRepositoryImpl implements GovUserRepository {
  GovUser? _currentUser;

  @override
  GovUser? getCurrentUser() => _currentUser;

  @override
  Future<GovUser> loginWithGovMock() async {
    await mockNetworkDelay(delay: const Duration(milliseconds: 700));
    _currentUser = const GovUser(
      nome: "Maria Silva",
      cpfMascara: "***.482.913-**",
      email: "maria.silva@cidadao.gov.br",
      endereco: "Av. Nossa Senhora de Fátima, 214 - Centro",
      bairro: "Centro",
      cidadeUf: "Parnaíba - PI",
    );
    return _currentUser!;
  }
}
