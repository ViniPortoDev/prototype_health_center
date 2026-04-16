import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:intl/intl.dart";
import "package:prototype_health_center/core/widgets/feature_page_scaffold.dart";
import "package:prototype_health_center/features/exams/domain/entities/exame.dart";
import "package:prototype_health_center/features/exams/domain/repositories/exames_repository.dart";

class ExamsPage extends StatefulWidget {
  const ExamsPage({super.key});

  @override
  State<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends State<ExamsPage> {
  late Future<List<Exame>> _future;
  var _depsReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_depsReady) return;
    _depsReady = true;
    _future = context.read<ExamesRepository>().listarExames();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = context.read<ExamesRepository>().listarExames();
    });
    await _future;
  }

  String _statusLabel(ExameStatus s) {
    return switch (s) {
      ExameStatus.disponivel => "Laudo disponível",
      ExameStatus.pendente => "Em processamento",
    };
  }

  IconData _iconeExame(Exame e) {
    final n = e.nome.toLowerCase();
    if (n.contains("hemo") || n.contains("sangue")) {
      return Icons.bloodtype_rounded;
    }
    if (n.contains("glic") || n.contains("glicemia")) {
      return Icons.monitor_heart_outlined;
    }
    if (n.contains("ultra") || n.contains("imagem") || n.contains("raio")) {
      return Icons.medical_services_outlined;
    }
    return Icons.science_outlined;
  }

  String _solicitanteExame(Exame e) {
    const nomes = ["Dra. Ana Costa", "Dr. Roberto Lima", "Dra. Carla Mendes"];
    return nomes[e.id.hashCode.abs() % nomes.length];
  }

  String _laboratorioExame(Exame e) {
    const labs = [
      "Laboratório Central — SMS Parnaíba",
      "Lab. Municipal — Unidade de análises",
    ];
    return labs[e.nome.hashCode.abs() % labs.length];
  }

  String _protocoloExame(Exame e) {
    final n = e.id.hashCode.abs() % 900000 + 100000;
    return "PI-${DateFormat("yy").format(e.data)}-$n";
  }

  Future<void> _openResultado(BuildContext context, Exame e) async {
    if (e.status == ExameStatus.pendente) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            e.previsaoTexto != null
                ? "Previsão de liberação: ${e.previsaoTexto}."
                : "Este exame ainda está sendo processado.",
          ),
        ),
      );
      return;
    }
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final icon = _iconeExame(e);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        final maxH = MediaQuery.sizeOf(ctx).height * 0.62;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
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
                      child: Icon(icon, color: cs.primary, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.nome,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _SheetMetaRow(
                            icon: Icons.tag_rounded,
                            text: "Protocolo ${_protocoloExame(e)}",
                          ),
                          const SizedBox(height: 4),
                          _SheetMetaRow(
                            icon: Icons.business_outlined,
                            text: _laboratorioExame(e),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxH),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        e.resultado ?? "Resultado indisponível no momento.",
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "O laudo pode incluir assinatura digital do laboratório.",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Download do PDF iniciado."),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text("Baixar PDF"),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text("Fechar"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat("dd/MM/yyyy");
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return FeaturePageScaffold(
      title: "Resultados de exames",
      subtitle: "Laudos liberados pela rede municipal",
      child: RefreshIndicator(
        color: cs.primary,
        onRefresh: _refresh,
        child: FutureBuilder<List<Exame>>(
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
            final list = snapshot.data ?? [];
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
                final e = list[i];
                final icon = _iconeExame(e);
                final disponivel = e.status == ExameStatus.disponivel;
                final previsao = e.previsaoTexto;

                return Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                  child: InkWell(
                    onTap: () => _openResultado(context, e),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: disponivel
                                  ? cs.primaryContainer.withValues(alpha: 0.55)
                                  : cs.surfaceContainerHighest.withValues(
                                      alpha: 0.9,
                                    ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              icon,
                              size: 30,
                              color: disponivel
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.nome,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _ExameInfoLine(
                                  icon: Icons.calendar_today_outlined,
                                  text: fmt.format(e.data),
                                  dense: true,
                                ),
                                const SizedBox(height: 4),
                                _ExameInfoLine(
                                  icon: Icons.badge_outlined,
                                  text: _solicitanteExame(e),
                                  dense: true,
                                ),
                                const SizedBox(height: 4),
                                _ExameInfoLine(
                                  icon: Icons.local_hospital_outlined,
                                  text: _laboratorioExame(e),
                                  dense: true,
                                ),
                                const SizedBox(height: 4),
                                _ExameInfoLine(
                                  icon: Icons.numbers_rounded,
                                  text: "Prot. ${_protocoloExame(e)}",
                                  dense: true,
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    _StatusChip(
                                      disponivel: disponivel,
                                      label: _statusLabel(e.status),
                                    ),
                                    if (previsao != null)
                                      Text(
                                        "Previsão: $previsao",
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: cs.onSurfaceVariant,
                                            ),
                                      ),
                                  ],
                                ),
                                if (disponivel) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Text(
                                        "Abrir laudo",
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: cs.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(
                                        Icons.open_in_new_rounded,
                                        size: 18,
                                        color: cs.primary,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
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

class _ExameInfoLine extends StatelessWidget {
  const _ExameInfoLine({
    required this.icon,
    required this.text,
    this.dense = false,
  });

  final IconData icon;
  final String text;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = dense
        ? Theme.of(context).textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.25,
          )
        : Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.3,
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: dense ? 15 : 18,
          color: cs.primary.withValues(alpha: 0.75),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.disponivel, required this.label});

  final bool disponivel;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: disponivel
            ? cs.primaryContainer.withValues(alpha: 0.55)
            : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: disponivel
              ? cs.primary.withValues(alpha: 0.35)
              : cs.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            disponivel
                ? Icons.check_circle_outline
                : Icons.hourglass_empty_rounded,
            size: 15,
            color: disponivel ? cs.primary : cs.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: disponivel ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetMetaRow extends StatelessWidget {
  const _SheetMetaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: cs.primary.withValues(alpha: 0.85)),
        const SizedBox(width: 6),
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

extension on Exame {
  String? get previsaoTexto {
    if (status != ExameStatus.pendente) return null;
    final prev = data.add(const Duration(days: 7));
    return DateFormat("dd/MM/yyyy").format(prev);
  }
}
