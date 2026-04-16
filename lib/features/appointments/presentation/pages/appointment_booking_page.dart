import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:intl/intl.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/agendar_consulta_use_case.dart";
import "package:prototype_health_center/features/appointments/presentation/cubit/appointment_booking_cubit.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/presentation/widgets/posto_foto_fake.dart";

class AppointmentBookingPage extends StatelessWidget {
  const AppointmentBookingPage({super.key, required this.posto});

  final PostoSaude posto;

  @override
  Widget build(BuildContext context) {
    final agendar = context.read<AgendarConsultaUseCase>();
    return BlocProvider(
      create: (_) =>
          AppointmentBookingCubit(agendarConsulta: agendar, posto: posto),
      child: const _AppointmentBookingView(),
    );
  }
}

class _AppointmentBookingView extends StatelessWidget {
  const _AppointmentBookingView();

  Future<void> _pickDate(BuildContext context) async {
    final cubit = context.read<AppointmentBookingCubit>();
    final hoje = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: hoje,
      firstDate: hoje,
      lastDate: hoje.add(const Duration(days: 60)),
      helpText: "Escolha o dia",
      cancelText: "Cancelar",
      confirmText: "OK",
    );
    if (picked != null && context.mounted) {
      cubit.definirData(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmtData = DateFormat("dd/MM/yyyy");
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return BlocBuilder<AppointmentBookingCubit, AppointmentBookingState>(
      builder: (context, state) {
        final cubit = context.read<AppointmentBookingCubit>();

        if (state.sucesso) {
          return Scaffold(
            backgroundColor: cs.surfaceContainerLowest,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Text(
                        "Agendamento",
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: cs.primary.withValues(alpha: 0.12),
                            blurRadius: 32,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 64,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      "Consulta agendada",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.35,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Guarde o horário. Os detalhes ficam na aba Consultas.",
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pop(true),
                      icon: const Icon(Icons.done_rounded),
                      label: const Text("Concluir"),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: cs.surfaceContainerLowest,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BookingBar(
                  title: "Agendar consulta",
                  subtitle: "Escolha data e horário na unidade",
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
                    children: [
                      _PostoBookingCard(posto: state.posto),
                      const SizedBox(height: 22),
                      _SectionTitle(
                        icon: Icons.calendar_month_rounded,
                        text: "Data",
                      ),
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        onPressed: state.loading
                            ? null
                            : () => _pickDate(context),
                        icon: const Icon(Icons.edit_calendar_rounded, size: 22),
                        label: Text(
                          state.dataSelecionada == null
                              ? "Escolher dia"
                              : fmtData.format(state.dataSelecionada!),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _SectionTitle(
                        icon: Icons.schedule_rounded,
                        text: "Horário",
                      ),
                      const SizedBox(height: 10),
                      if (state.dataSelecionada == null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.touch_app_rounded,
                                color: cs.onSurfaceVariant,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "Primeiro escolha a data acima.",
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: cubit.horariosDisponiveis.map((h) {
                            final selected = state.horarioSelecionado == h;
                            return FilterChip(
                              label: Text(h),
                              selected: selected,
                              onSelected: state.loading
                                  ? null
                                  : (_) => cubit.definirHorario(h),
                              showCheckmark: false,
                              avatar: Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.schedule_rounded,
                                size: 18,
                                color: selected
                                    ? cs.onSecondaryContainer
                                    : cs.onSurfaceVariant,
                              ),
                            );
                          }).toList(),
                        ),
                      if (state.erro != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cs.errorContainer.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: cs.error,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  state.erro!,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: cs.onErrorContainer,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        onPressed: state.podeConfirmar
                            ? () => cubit.confirmar()
                            : null,
                        icon: state.loading
                            ? const SizedBox.shrink()
                            : const Icon(Icons.event_available_rounded),
                        label: state.loading
                            ? SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: cs.onPrimary,
                                ),
                              )
                            : const Text("Confirmar agendamento"),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BookingBar extends StatelessWidget {
  const _BookingBar({required this.title, this.subtitle, required this.onBack});

  final String title;
  final String? subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              foregroundColor: cs.onSurface,
              padding: const EdgeInsets.all(10),
              minimumSize: const Size(40, 40),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.35,
                      height: 1.25,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostoBookingCard extends StatelessWidget {
  const _PostoBookingCard({required this.posto});

  final PostoSaude posto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final fotoAsset = postoFotoAssetPath(posto);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: SizedBox(
          height: 132,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 108,
                child: Image.asset(
                  fotoAsset,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: cs.surfaceContainerHighest,
                    child: Icon(
                      Icons.local_hospital_rounded,
                      size: 36,
                      color: cs.primary.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_hospital_outlined,
                            size: 18,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "Unidade",
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        posto.nome,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        posto.endereco,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 22, color: cs.primary.withValues(alpha: 0.9)),
        const SizedBox(width: 10),
        Text(
          text,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}
