import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:prototype_health_center/app.dart";
import "package:prototype_health_center/features/auth/data/repositories/gov_user_repository_impl.dart";
import "package:prototype_health_center/features/auth/domain/repositories/gov_user_repository.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/get_current_gov_user_use_case.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/login_with_gov_use_case.dart";
import "package:prototype_health_center/features/appointments/data/repositories/consultas_repository_impl.dart";
import "package:prototype_health_center/features/appointments/domain/repositories/consultas_repository.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/agendar_consulta_use_case.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/listar_consultas_use_case.dart";
import "package:prototype_health_center/features/exams/data/repositories/exames_repository_impl.dart";
import "package:prototype_health_center/features/exams/domain/repositories/exames_repository.dart";
import "package:prototype_health_center/features/home/data/datasources/postos_local_datasource.dart";
import "package:prototype_health_center/features/home/data/repositories/postos_repository_impl.dart";
import "package:prototype_health_center/features/home/domain/repositories/postos_repository.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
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
          create: (c) => GetCurrentGovUserUseCase(c.read<GovUserRepository>()),
        ),
        RepositoryProvider<ConsultasRepository>(
          create: (_) => ConsultasRepositoryImpl(),
        ),
        RepositoryProvider<ListarConsultasUseCase>(
          create: (c) => ListarConsultasUseCase(c.read<ConsultasRepository>()),
        ),
        RepositoryProvider<AgendarConsultaUseCase>(
          create: (c) => AgendarConsultaUseCase(c.read<ConsultasRepository>()),
        ),
        RepositoryProvider<ExamesRepository>(
          create: (_) => ExamesRepositoryImpl(),
        ),
      ],
      child: const SaudeFacilApp(),
    ),
  );
}
