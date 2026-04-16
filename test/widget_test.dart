import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_test/flutter_test.dart";
import "package:prototype_health_center/app.dart";
import "package:prototype_health_center/features/auth/data/repositories/gov_user_repository_impl.dart";
import "package:prototype_health_center/features/auth/domain/repositories/gov_user_repository.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/get_current_gov_user_use_case.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/login_with_gov_use_case.dart";
import "package:prototype_health_center/features/appointments/data/repositories/consultas_repository_impl.dart";
import "package:prototype_health_center/features/appointments/domain/repositories/consultas_repository.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/agendar_consulta_use_case.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/listar_consultas_use_case.dart";
import "package:prototype_health_center/features/auth/presentation/pages/login_page.dart";
import "package:prototype_health_center/features/exams/data/repositories/exames_repository_impl.dart";
import "package:prototype_health_center/features/exams/domain/repositories/exames_repository.dart";
import "package:prototype_health_center/features/home/data/datasources/postos_local_datasource.dart";
import "package:prototype_health_center/features/home/data/repositories/postos_repository_impl.dart";
import "package:prototype_health_center/features/home/domain/repositories/postos_repository.dart";
import "package:prototype_health_center/shell/main_shell.dart";

void main() {
  testWidgets("Splash → login gov.br → shell com navegação inferior", (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<PostosRepository>(
            create: (_) => PostosRepositoryImpl(PostosLocalDataSource()),
          ),
          RepositoryProvider<GovUserRepository>(
            create: (_) => GovUserRepositoryImpl(),
          ),
          RepositoryProvider<LoginWithGovUseCase>(
            create: (c) => LoginWithGovUseCase(c.read<GovUserRepository>()),
          ),
          RepositoryProvider<GetCurrentGovUserUseCase>(
            create: (c) =>
                GetCurrentGovUserUseCase(c.read<GovUserRepository>()),
          ),
          RepositoryProvider<ConsultasRepository>(
            create: (_) => ConsultasRepositoryImpl(),
          ),
          RepositoryProvider<ListarConsultasUseCase>(
            create: (c) =>
                ListarConsultasUseCase(c.read<ConsultasRepository>()),
          ),
          RepositoryProvider<AgendarConsultaUseCase>(
            create: (c) =>
                AgendarConsultaUseCase(c.read<ConsultasRepository>()),
          ),
          RepositoryProvider<ExamesRepository>(
            create: (_) => ExamesRepositoryImpl(),
          ),
        ],
        child: const SaudeFacilApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);

    await tester.tap(find.text("Entrar com gov.br"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text("Início"), findsOneWidget);
  });
}
