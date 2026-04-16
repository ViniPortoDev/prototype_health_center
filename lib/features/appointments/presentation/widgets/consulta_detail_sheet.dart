import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";

Future<void> showConsultaDetailSheet({
  required BuildContext context,
  required Consulta consulta,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final fmt = DateFormat("dd/MM/yyyy 'às' HH:mm");
  final protocolo =
      "AG-${DateFormat("yy").format(consulta.dataHora)}-${consulta.id.hashCode.abs() % 900000 + 100000}";

  String statusLabel(ConsultaStatus s) {
    return switch (s) {
      ConsultaStatus.agendada => "Agendada",
      ConsultaStatus.cancelada => "Cancelada",
      ConsultaStatus.realizada => "Realizada",
    };
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: cs.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.medical_services_outlined,
                      color: cs.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Consulta agendada",
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          consulta.nomePosto,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.tag_rounded,
                      text: "Protocolo $protocolo",
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      icon: Icons.calendar_month_outlined,
                      text: fmt.format(consulta.dataHora),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      icon: Icons.flag_outlined,
                      text: "Situação: ${statusLabel(consulta.status)}",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.health_and_safety_outlined,
                    size: 22,
                    color: cs.primary.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Leve documento com foto e cartão do SUS. "
                      "Chegue alguns minutos antes do horário.",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded),
                label: const Text("Fechar"),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: cs.primary.withValues(alpha: 0.88)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.35,
                ),
          ),
        ),
      ],
    );
  }
}
