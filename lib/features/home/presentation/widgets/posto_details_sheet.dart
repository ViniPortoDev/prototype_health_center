import "package:flutter/material.dart";
import "package:prototype_health_center/features/appointments/presentation/pages/appointment_booking_page.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/presentation/widgets/posto_foto_fake.dart";

String _telefoneUnidade(String postoId) {
  final n = postoId.hashCode.abs() % 9000 + 1000;
  return "(86) 3321-$n";
}

Future<void> showPostoDetailsSheet({
  required BuildContext context,
  required PostoSaude posto,
  required bool disponivelParaAgendamento,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: cs.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        minChildSize: 0.38,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return CustomScrollView(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: _PostoHeroFoto(
                    posto: posto,
                    disponivelParaAgendamento: disponivelParaAgendamento,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      posto.nome,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        letterSpacing: -0.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _PillChip(
                          icon: Icons.location_city_rounded,
                          label: posto.bairro,
                          filled: true,
                        ),
                        _PillChip(
                          icon: Icons.schedule_rounded,
                          label: "Seg a sex · 7h–17h",
                          filled: false,
                        ),
                        _PillChip(
                          icon: disponivelParaAgendamento
                              ? Icons.check_circle_outline_rounded
                              : Icons.block_rounded,
                          label: disponivelParaAgendamento
                              ? "Agendamento no app"
                              : "Fora da sua área",
                          filled: false,
                          foreground: disponivelParaAgendamento
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _InfoCard(
                      icon: Icons.place_outlined,
                      title: "Endereço da unidade",
                      child: Text(
                        posto.endereco,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.45,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoCard(
                      icon: Icons.call_outlined,
                      title: "Contato da unidade",
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _telefoneUnidade(posto.id),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "agendamento@saude.parnaiba.pi.gov.br",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (disponivelParaAgendamento)
                      FilledButton.icon(
                        onPressed: () async {
                          Navigator.of(ctx).pop();
                          final agendou = await Navigator.of(context)
                              .push<bool>(
                                MaterialPageRoute<bool>(
                                  builder: (_) =>
                                      AppointmentBookingPage(posto: posto),
                                ),
                              );
                          if (agendou == true && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: const Text(
                                  "Consulta registrada. Veja em \"Consultas\".",
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.event_available_rounded),
                        label: const Text("Agendar consulta"),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest.withValues(
                            alpha: 0.65,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: cs.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          "Este posto está fora da sua área de atendimento para agendamento pelo app.",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text("Fechar"),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _PostoHeroFoto extends StatelessWidget {
  const _PostoHeroFoto({
    required this.posto,
    required this.disponivelParaAgendamento,
  });

  final PostoSaude posto;
  final bool disponivelParaAgendamento;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final url = postoFotoUrlFake(posto);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              url,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return ColoredBox(
                  color: cs.surfaceContainerHigh,
                  child: Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: cs.primary.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                );
              },
              errorBuilder: (_, __, ___) => ColoredBox(
                color: cs.surfaceContainerHighest,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.local_hospital_rounded,
                      size: 56,
                      color: cs.primary.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Foto da unidade",
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.72),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Unidade de saúde",
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            height: 1.25,
                          ),
                        ),
                      ),
                      Icon(
                        disponivelParaAgendamento
                            ? Icons.verified_rounded
                            : Icons.visibility_rounded,
                        color: disponivelParaAgendamento
                            ? Colors.lightGreenAccent.shade100
                            : Colors.white70,
                        size: 26,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillChip extends StatelessWidget {
  const _PillChip({
    required this.icon,
    required this.label,
    required this.filled,
    this.foreground,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final fg = foreground ?? (filled ? cs.onPrimaryContainer : cs.onSurface);

    return Material(
      color: filled
          ? cs.primaryContainer.withValues(alpha: 0.55)
          : cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: fg.withValues(alpha: 0.9)),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 22, color: cs.primary.withValues(alpha: 0.9)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
