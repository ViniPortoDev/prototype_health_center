import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:prototype_health_center/features/appointments/presentation/pages/appointments_page.dart";
import "package:prototype_health_center/features/exams/presentation/pages/exams_page.dart";
import "package:prototype_health_center/features/home/domain/repositories/postos_repository.dart";
import "package:prototype_health_center/features/home/domain/use_cases/get_postos_use_case.dart";
import "package:prototype_health_center/features/home/presentation/bloc/home_map_bloc.dart";
import "package:prototype_health_center/features/home/presentation/pages/home_page.dart";
import "package:prototype_health_center/features/profile/presentation/pages/profile_page.dart";

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  int _appointmentsSession = 0;

  void _onDestinationSelected(int i) {
    setState(() {
      // Nova sessão ao abrir Consultas: recarrega a lista a partir do repositório em memória
      // (novos agendamentos aparecem sem persistência local em disco).
      if (i == 1) {
        _appointmentsSession++;
      }
      _index = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          BlocProvider(
            create: (ctx) => HomeMapBloc(
              getPostosUseCase: GetPostosUseCase(ctx.read<PostosRepository>()),
            )..add(const HomeMapStarted()),
            child: const HomePage(),
          ),
          AppointmentsPage(key: ValueKey<int>(_appointmentsSession)),
          const ExamsPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Material(
          color: cs.surface,
          elevation: 10,
          shadowColor: Colors.black.withValues(alpha: 0.12),
          surfaceTintColor: Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: NavigationBar(
            height: 72,
            selectedIndex: _index,
            onDestinationSelected: _onDestinationSelected,
            backgroundColor: Colors.transparent,
            elevation: 0,
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            indicatorColor: cs.primary.withValues(alpha: 0.2),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map_rounded),
                label: "Início",
              ),
              NavigationDestination(
                icon: Icon(Icons.event_note_outlined),
                selectedIcon: Icon(Icons.event_note_rounded),
                label: "Consultas",
              ),
              NavigationDestination(
                icon: Icon(Icons.biotech_outlined),
                selectedIcon: Icon(Icons.biotech_rounded),
                label: "Exames",
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: "Perfil",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
