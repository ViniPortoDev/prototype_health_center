import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:intl/intl.dart";
import "package:prototype_health_center/core/widgets/feature_page_scaffold.dart";
import "package:prototype_health_center/features/appointments/domain/entities/consulta.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/listar_consultas_use_case.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/get_current_gov_user_use_case.dart";
import "package:prototype_health_center/features/exams/domain/entities/exame.dart";
import "package:prototype_health_center/features/exams/domain/repositories/exames_repository.dart";

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<_ProfileSummary>? _summaryFuture;
  var _depsReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_depsReady) return;
    _depsReady = true;
    _summaryFuture = _carregarResumo();
  }

  Future<_ProfileSummary> _carregarResumo() async {
    final listar = context.read<ListarConsultasUseCase>();
    final examesRepo = context.read<ExamesRepository>();
    final consultas = await listar();
    final exames = await examesRepo.listarExames();

    final agendadas = consultas
        .where((c) => c.status == ConsultaStatus.agendada)
        .toList();
    final agora = DateTime.now();
    final futuras = agendadas.where((c) => c.dataHora.isAfter(agora)).toList()
      ..sort((a, b) => a.dataHora.compareTo(b.dataHora));
    final proxima = futuras.isNotEmpty ? futuras.first : null;

    final laudosOk = exames.where((e) => e.status == ExameStatus.disponivel).length;
    final comLaudo = exames.where((e) => e.status == ExameStatus.disponivel).toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    final ultimoLaudo = comLaudo.isNotEmpty ? comLaudo.first : null;

    return _ProfileSummary(
      countConsultasAgendadas: agendadas.length,
      countLaudosDisponiveis: laudosOk,
      proximaConsulta: proxima,
      ultimoLaudoDisponivel: ultimoLaudo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final usuario = context.read<GetCurrentGovUserUseCase>()();
    final fmtDataHora = DateFormat("dd/MM/yyyy 'às' HH:mm");
    final fmtData = DateFormat("dd/MM/yyyy");

    return FeaturePageScaffold(
      title: "Perfil",
      subtitle: "Seus dados e resumo de saúde",
      child: FutureBuilder<_ProfileSummary>(
        future: _summaryFuture,
        builder: (context, snap) {
          final resumo = snap.data;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              28 + kMainShellFloatingNavOverlay,
            ),
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cs.primaryContainer.withValues(alpha: 0.55),
                      cs.surfaceContainerLow,
                    ],
                  ),
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cs.surface,
                          boxShadow: [
                            BoxShadow(
                              color: cs.primary.withValues(alpha: 0.18),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          size: 50,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              size: 16,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "gov.br",
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        usuario?.nome ?? "Maria Silva",
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        usuario == null
                            ? "Cartão do SUS"
                            : usuario.cpfMascara,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        usuario?.email ?? "maria.silva@cidadao.gov.br",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ProfileSectionCard(
                icon: Icons.home_work_outlined,
                title: "Endereço cadastrado",
                child: Text(
                  usuario == null
                      ? "Entre com gov.br para exibir seu endereço cadastrado."
                      : "${usuario.endereco}, ${usuario.cidadeUf}",
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.45,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                "Resumo",
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurfaceVariant,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 10),
              if (snap.connectionState == ConnectionState.waiting)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (resumo != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: _ResumoStatTile(
                        icon: Icons.event_available_rounded,
                        valor: "${resumo.countConsultasAgendadas}",
                        legenda: "Consultas\nagendadas",
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ResumoStatTile(
                        icon: Icons.description_outlined,
                        valor: "${resumo.countLaudosDisponiveis}",
                        legenda: "Laudos de\nexames",
                        color: cs.tertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (resumo.proximaConsulta != null) ...[
                  Text(
                    "Próxima consulta",
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: cs.primaryContainer.withValues(alpha: 0.28),
                      border: Border.all(
                        color: cs.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resumo.proximaConsulta!.nomePosto,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ProfileInfoLine(
                            icon: Icons.event_rounded,
                            text: fmtDataHora.format(
                              resumo.proximaConsulta!.dataHora,
                            ),
                            dense: false,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Chegue com antecedência e leve documento com foto e cartão do SUS.",
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.4,
                              color: cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Text(
                    "Próxima consulta",
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: cs.surfaceContainerLow,
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        "Nenhuma consulta futura na agenda.",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
                if (resumo.ultimoLaudoDisponivel != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    "Último laudo liberado",
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: cs.surfaceContainerLow,
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resumo.ultimoLaudoDisponivel!.nome,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Coleta em ${fmtData.format(resumo.ultimoLaudoDisponivel!.data)}",
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ProfileSummary {
  const _ProfileSummary({
    required this.countConsultasAgendadas,
    required this.countLaudosDisponiveis,
    this.proximaConsulta,
    this.ultimoLaudoDisponivel,
  });

  final int countConsultasAgendadas;
  final int countLaudosDisponiveis;
  final Consulta? proximaConsulta;
  final Exame? ultimoLaudoDisponivel;
}

class _ResumoStatTile extends StatelessWidget {
  const _ResumoStatTile({
    required this.icon,
    required this.valor,
    required this.legenda,
    required this.color,
  });

  final IconData icon;
  final String valor;
  final String legenda;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              valor,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              legenda,
              style: theme.textTheme.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.25,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSectionCard extends StatelessWidget {
  const _ProfileSectionCard({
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
        borderRadius: BorderRadius.circular(18),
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: cs.primary.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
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

class _ProfileInfoLine extends StatelessWidget {
  const _ProfileInfoLine({
    required this.icon,
    required this.text,
    this.dense = true,
  });

  final IconData icon;
  final String text;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: dense ? 17 : 18,
          color: cs.primary.withValues(alpha: 0.75),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: dense
                ? Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.3,
                    )
                : Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.35,
                    ),
          ),
        ),
      ],
    );
  }
}
