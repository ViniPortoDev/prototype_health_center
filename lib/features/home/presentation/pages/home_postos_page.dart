import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:prototype_health_center/core/widgets/feature_page_scaffold.dart";
import "package:prototype_health_center/features/auth/domain/entities/gov_user.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/get_current_gov_user_use_case.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/presentation/bloc/home_map_bloc.dart";
import "package:prototype_health_center/features/home/presentation/widgets/posto_foto_fake.dart";

/// Lista de postos (aba principal anteriormente "Início").
class HomePostosPage extends StatelessWidget {
  const HomePostosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return BlocBuilder<HomeMapBloc, HomeMapState>(
      builder: (context, state) {
        if (state is HomeMapLoading || state is HomeMapInitial) {
          return Scaffold(
            backgroundColor: cs.surfaceContainerLowest,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: cs.primary.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Carregando postos…",
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (state is HomeMapFailure) {
          return Scaffold(
            backgroundColor: cs.surfaceContainerLowest,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.wifi_off_rounded, size: 48, color: cs.error),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => context.read<HomeMapBloc>().add(
                          const HomeMapStarted(),
                        ),
                        child: const Text("Tentar de novo"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        if (state is! HomeMapReady) {
          return const SizedBox.shrink();
        }

        final bloc = context.read<HomeMapBloc>();
        final usuario = context.read<GetCurrentGovUserUseCase>()();
        if (usuario == null) {
          return const SizedBox.shrink();
        }

        return FeaturePageScaffold(
          title: "Postos",
          subtitle: "Unidades de saúde em Parnaíba",
          child: _PostosList(
            postos: state.postos,
            usuario: usuario,
            onPostoTap: (p) => bloc.add(HomeMapPostoSelected(p.id)),
          ),
        );
      },
    );
  }
}

class _PostosList extends StatelessWidget {
  const _PostosList({
    required this.postos,
    required this.usuario,
    required this.onPostoTap,
  });

  final List<PostoSaude> postos;
  final GovUser usuario;
  final void Function(PostoSaude posto) onPostoTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        16,
        8,
        16,
        24 + kMainShellFloatingNavOverlay,
      ),
      itemCount: postos.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final p = postos[index];
        final disponivel = p.atendeBairro(usuario.bairro);
        final fotoAsset = postoFotoAssetPath(p);
        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.45)),
          ),
          child: InkWell(
            onTap: () => onPostoTap(p),
            child: SizedBox(
              height: 128,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 124,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          fotoAsset,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          errorBuilder: (_, __, ___) => ColoredBox(
                            color: cs.surfaceContainerHighest,
                            child: Icon(
                              Icons.local_hospital_rounded,
                              size: 40,
                              color: cs.primary.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          top: 8,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: disponivel
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    disponivel
                                        ? Icons.event_available_rounded
                                        : Icons.visibility_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    disponivel ? "Agendar" : "Fora",
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.nome,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: cs.primary.withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  p.bairro,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: cs.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Text(
                              p.endereco,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                                height: 1.3,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Seg–Sex · 7h–17h",
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "Detalhes",
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
