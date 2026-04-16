import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:prototype_health_center/features/appointments/presentation/pages/appointments_page.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/get_current_gov_user_use_case.dart";
import "package:prototype_health_center/features/exams/presentation/pages/exams_page.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/domain/repositories/postos_repository.dart";
import "package:prototype_health_center/features/home/domain/use_cases/get_postos_use_case.dart";
import "package:prototype_health_center/features/home/presentation/bloc/home_map_bloc.dart";
import "package:prototype_health_center/features/home/presentation/pages/home_map_page.dart";
import "package:prototype_health_center/features/home/presentation/pages/home_postos_page.dart";
import "package:prototype_health_center/features/home/presentation/widgets/posto_details_sheet.dart";
import "package:prototype_health_center/features/profile/presentation/pages/profile_page.dart";

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// Inicia no mapa (centro da bottom bar); 0 = Postos, 1 = Consultas, 2 = Mapa, …
  int _index = 2;
  int _appointmentsSession = 0;

  void _onDestinationSelected(int i) {
    setState(() {
      if (i == 1) {
        _appointmentsSession++;
      }
      _index = i;
    });
  }

  Future<void> _openPostoSheet(BuildContext context, PostoSaude posto) async {
    final usuario = context.read<GetCurrentGovUserUseCase>()();
    if (usuario == null) return;
    await showPostoDetailsSheet(
      context: context,
      posto: posto,
      disponivelParaAgendamento: posto.atendeBairro(usuario.bairro),
    );
    if (!context.mounted) return;
    context.read<HomeMapBloc>().add(const HomeMapSelectionCleared());
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocProvider(
      create: (ctx) => HomeMapBloc(
        getPostosUseCase: GetPostosUseCase(ctx.read<PostosRepository>()),
      )..add(const HomeMapStarted()),
      child: BlocListener<HomeMapBloc, HomeMapState>(
        listenWhen: (prev, next) =>
            next is HomeMapReady &&
            next.selected != null &&
            (prev is! HomeMapReady || prev.selected != next.selected),
        listener: (context, state) {
          if (state is HomeMapReady && state.selected != null) {
            _openPostoSheet(context, state.selected!);
          }
        },
        child: Scaffold(
          backgroundColor: cs.surfaceContainerLowest,
          extendBody: true,
          body: IndexedStack(
            index: _index,
            children: [
              const HomePostosPage(),
              AppointmentsPage(key: ValueKey<int>(_appointmentsSession)),
              const HomeMapPage(),
              const ExamsPage(),
              const ProfilePage(),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: _MainShellBottomBar(
              index: _index,
              onSelect: _onDestinationSelected,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom bar com 5 destinos: o mapa central é um botão circular elevado (padrão “hero” do app).
class _MainShellBottomBar extends StatelessWidget {
  const _MainShellBottomBar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const fabSize = 64.0;
    const barHeight = 62.0;
    const barTopOffset = 18.0;

    return SizedBox(
      height: barHeight + barTopOffset,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: barTopOffset,
            left: 0,
            right: 0,
            child: PhysicalShape(
              clipper: const _BottomBarNotchClipper(
                notchRadius: fabSize / 2,
                notchCenterY: (fabSize / 2) - barTopOffset,
              ),
              color: cs.surface,
              elevation: 10,
              shadowColor: Colors.black.withValues(alpha: 0.14),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: barHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _SideNavSlot(
                          icon: Icons.local_hospital_outlined,
                          selectedIcon: Icons.local_hospital_rounded,
                          label: "Postos",
                          selected: index == 0,
                          onTap: () => onSelect(0),
                        ),
                      ),
                      Expanded(
                        child: _SideNavSlot(
                          icon: Icons.event_note_outlined,
                          selectedIcon: Icons.event_note_rounded,
                          label: "Consultas",
                          selected: index == 1,
                          onTap: () => onSelect(1),
                        ),
                      ),
                      const SizedBox(width: fabSize + 8),
                      Expanded(
                        child: _SideNavSlot(
                          icon: Icons.biotech_outlined,
                          selectedIcon: Icons.biotech_rounded,
                          label: "Exames",
                          selected: index == 3,
                          onTap: () => onSelect(3),
                        ),
                      ),
                      Expanded(
                        child: _SideNavSlot(
                          icon: Icons.person_outline_rounded,
                          selectedIcon: Icons.person_rounded,
                          label: "Perfil",
                          selected: index == 4,
                          onTap: () => onSelect(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            child: _CenterMapFab(
              selected: index == 2,
              onTap: () => onSelect(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBarNotchClipper extends CustomClipper<Path> {
  const _BottomBarNotchClipper({
    required this.notchRadius,
    required this.notchCenterY,
  });

  final double notchRadius;
  final double notchCenterY;

  @override
  Path getClip(Size size) {
    const cornerRadius = 26.0;
    final host = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(cornerRadius),
        ),
      );
    final notch = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width / 2, notchCenterY),
          radius: notchRadius,
        ),
      );

    return Path.combine(PathOperation.difference, host, notch);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _SideNavSlot extends StatelessWidget {
  const _SideNavSlot({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = selected ? cs.primary : cs.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? selectedIcon : icon, size: 24, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: 0.1,
                  color: color,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterMapFab extends StatelessWidget {
  const _CenterMapFab({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final background = selected
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.primary, Color.lerp(cs.primary, cs.tertiary, 0.18)!],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.surface, cs.surfaceContainerHigh],
          );

    return Tooltip(
      message: "Mapa",
      child: Semantics(
        button: true,
        label: "Abrir mapa",
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: background,
            border: Border.all(
              color: selected ? cs.surface.withValues(alpha: 0.95) : cs.surface,
              width: 5,
            ),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: selected ? 0.32 : 0.12),
                blurRadius: selected ? 22 : 14,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: Icon(
                  Icons.map_rounded,
                  size: 30,
                  color: selected ? cs.onPrimary : cs.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
