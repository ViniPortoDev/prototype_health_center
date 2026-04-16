import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:intl/intl.dart";
import "package:prototype_health_center/core/widgets/feature_page_scaffold.dart";
import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/listar_consultas_use_case.dart";
import "package:prototype_health_center/features/appointments/presentation/widgets/consulta_detail_sheet.dart";

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  late Future<List<Consulta>> _future;
  var _depsReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_depsReady) return;
    _depsReady = true;
    _future = _load();
  }

  Future<List<Consulta>> _load() => context.read<ListarConsultasUseCase>()();

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  String _statusLabel(ConsultaStatus s) {
    return switch (s) {
      ConsultaStatus.agendada => "Agendada",
      ConsultaStatus.cancelada => "Cancelada",
      ConsultaStatus.realizada => "Realizada",
    };
  }

  (IconData, Color, Color) _statusVisual(ConsultaStatus s, ColorScheme cs) {
    return switch (s) {
      ConsultaStatus.agendada => (
          Icons.event_available_rounded,
          cs.primaryContainer.withValues(alpha: 0.65),
          cs.primary,
        ),
      ConsultaStatus.cancelada => (
          Icons.event_busy_rounded,
          cs.errorContainer.withValues(alpha: 0.45),
          cs.error,
        ),
      ConsultaStatus.realizada => (
          Icons.check_circle_outline_rounded,
          cs.tertiaryContainer.withValues(alpha: 0.55),
          cs.tertiary,
        ),
    };
  }

  String _protocoloFake(Consulta c) {
    final n = c.id.hashCode.abs() % 900000 + 100000;
    return "AG-${DateFormat("yy").format(c.dataHora)}-$n";
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat("dd/MM/yyyy 'às' HH:mm");
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return FeaturePageScaffold(
      title: "Minhas consultas",
      subtitle: "Parnaíba — agendamentos pelo app",
      child: RefreshIndicator(
        color: cs.primary,
        onRefresh: _refresh,
        child: FutureBuilder<List<Consulta>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.35,
                    child: Center(
                      child: CircularProgressIndicator(color: cs.primary),
                    ),
                  ),
                ],
              );
            }
            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: cs.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.cloud_off_outlined,
                              size: 48,
                              color: cs.error.withValues(alpha: 0.85),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              "Não foi possível carregar",
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Puxe a lista para baixo para tentar de novo.",
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            final list = snapshot.data ?? [];
            if (list.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primaryContainer.withValues(alpha: 0.45),
                          ),
                          child: Icon(
                            Icons.calendar_month_rounded,
                            size: 44,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Nenhuma consulta ainda",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "No mapa, escolha um posto do seu bairro e toque em "
                          "\"Agendar consulta\".",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.45,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                16,
                8,
                16,
                24 + kMainShellFloatingNavOverlay,
              ),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final c = list[i];
                final (icon, bg, fg) = _statusVisual(c.status, cs);
                return DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: cs.surface,
                    border: Border.all(
                      color: cs.outlineVariant.withValues(alpha: 0.45),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(17),
                      onTap: () => showConsultaDetailSheet(
                        context: context,
                        consulta: c,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(icon, color: fg, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.nomePosto,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _ConsultaMeta(
                                    icon: Icons.schedule_rounded,
                                    text: fmt.format(c.dataHora),
                                  ),
                                  const SizedBox(height: 4),
                                  _ConsultaMeta(
                                    icon: Icons.tag_rounded,
                                    text: _protocoloFake(c),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      color: bg.withValues(alpha: 0.85),
                                      border: Border.all(
                                        color: fg.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.flag_outlined,
                                          size: 14,
                                          color: fg,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          _statusLabel(c.status),
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: fg,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Text(
                                        "Ver detalhes",
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: cs.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 20,
                                        color: cs.primary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ConsultaMeta extends StatelessWidget {
  const _ConsultaMeta({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: cs.primary.withValues(alpha: 0.8),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.3,
                ),
          ),
        ),
      ],
    );
  }
}
