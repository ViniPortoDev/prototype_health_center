import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:google_maps_flutter/google_maps_flutter.dart";
import "package:prototype_health_center/features/auth/domain/entities/gov_user.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/get_current_gov_user_use_case.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/presentation/bloc/home_map_bloc.dart";
import "package:prototype_health_center/core/widgets/feature_page_scaffold.dart";
import "package:prototype_health_center/features/home/presentation/widgets/posto_details_sheet.dart";
import "package:prototype_health_center/features/home/presentation/widgets/posto_foto_fake.dart";

/// Centro urbano de Parnaíba (PI) — delta do Rio Igaraçu / litoral piauiense.
const LatLng _kInitialCenter = LatLng(-2.9050, -41.7765);
const double _kInitialZoom = 14.0;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  GoogleMapController? _mapController;
  int _selectedTab = 0;

  void _onTabControllerTick() {
    if (!mounted || _tabController.indexIsChanging) return;
    if (_selectedTab != _tabController.index) {
      setState(() => _selectedTab = _tabController.index);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabControllerTick);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabControllerTick);
    _tabController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  bool _podeAgendar(PostoSaude posto, GovUser usuario) =>
      posto.atendeBairro(usuario.bairro);

  Set<Marker> _buildMarkers(
    List<PostoSaude> postos,
    GovUser usuario,
    HomeMapBloc bloc,
  ) {
    return postos
        .map(
          (p) => Marker(
            markerId: MarkerId(p.id),
            position: LatLng(p.latitude, p.longitude),
            infoWindow: InfoWindow(title: p.nome),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              _podeAgendar(p, usuario)
                  ? BitmapDescriptor.hueGreen
                  : BitmapDescriptor.hueRed,
            ),
            onTap: () => bloc.add(HomeMapPostoSelected(p.id)),
          ),
        )
        .toSet();
  }

  Future<void> _openSheetIfSelected(
    PostoSaude? selected,
    GovUser usuario,
  ) async {
    if (selected == null || !mounted) return;
    await showPostoDetailsSheet(
      context: context,
      posto: selected,
      disponivelParaAgendamento: _podeAgendar(selected, usuario),
    );
    if (!mounted) return;
    context.read<HomeMapBloc>().add(const HomeMapSelectionCleared());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      body: BlocConsumer<HomeMapBloc, HomeMapState>(
        listenWhen: (prev, next) =>
            next is HomeMapReady &&
            next.selected != null &&
            (prev is! HomeMapReady || prev.selected != next.selected),
        listener: (context, state) {
          final usuario = context.read<GetCurrentGovUserUseCase>()();
          if (state is HomeMapReady && state.selected != null) {
            if (usuario == null) return;
            _openSheetIfSelected(state.selected, usuario);
          }
        },
        builder: (context, state) {
          if (state is HomeMapLoading || state is HomeMapInitial) {
            return Center(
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
            );
          }
          if (state is HomeMapFailure) {
            return SafeArea(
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
          final markers = _buildMarkers(state.postos, usuario, bloc);
          final listTopPadding = MediaQuery.paddingOf(context).top + 62;

          return Stack(
            fit: StackFit.expand,
            children: [
              TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  GoogleMap(
                    initialCameraPosition: const CameraPosition(
                      target: _kInitialCenter,
                      zoom: _kInitialZoom,
                    ),
                    markers: markers,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: true,
                    mapToolbarEnabled: false,
                    onMapCreated: (c) => _mapController = c,
                  ),
                  ColoredBox(
                    color: cs.surfaceContainerLowest,
                    child: _PostosList(
                      postos: state.postos,
                      usuario: usuario,
                      topPadding: listTopPadding,
                      onPostoTap: (p) => bloc.add(HomeMapPostoSelected(p.id)),
                    ),
                  ),
                ],
              ),
              SafeArea(
                minimum: const EdgeInsets.only(top: 4),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _FloatingMapTabBar(
                      selectedTab: _selectedTab,
                      onTabSelected: (i) {
                        setState(() => _selectedTab = i);
                        _tabController.animateTo(i);
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FloatingMapTabBar extends StatelessWidget {
  const _FloatingMapTabBar({
    required this.selectedTab,
    required this.onTabSelected,
  });

  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final segmentTextStyle = theme.textTheme.titleSmall?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
    );

    return Material(
      color: cs.surface,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            textStyle: segmentTextStyle,
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            side: BorderSide.none,
            selectedBackgroundColor: cs.primary,
            selectedForegroundColor: cs.onPrimary,
            backgroundColor: Colors.transparent,
            foregroundColor: cs.onSurface,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            minimumSize: const Size(0, 44),
          ),
          segments: [
            ButtonSegment<int>(
              value: 0,
              label: const Text("Mapa"),
              icon: const Icon(Icons.map_rounded, size: 20),
            ),
            ButtonSegment<int>(
              value: 1,
              label: const Text("Postos"),
              icon: const Icon(Icons.local_hospital_rounded, size: 20),
            ),
          ],
          selected: {selectedTab},
          onSelectionChanged: (Set<int> picked) => onTabSelected(picked.first),
        ),
      ),
    );
  }
}

class _PostosList extends StatelessWidget {
  const _PostosList({
    required this.postos,
    required this.usuario,
    required this.onPostoTap,
    required this.topPadding,
  });

  final List<PostoSaude> postos;
  final GovUser usuario;
  final double topPadding;
  final void Function(PostoSaude posto) onPostoTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        16,
        topPadding,
        16,
        24 + kMainShellFloatingNavOverlay,
      ),
      itemCount: postos.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final p = postos[index];
        final disponivel = p.atendeBairro(usuario.bairro);
        final fotoUrl = postoFotoUrlFake(p, width: 280, height: 200);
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
                        Image.network(
                          fotoUrl,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return ColoredBox(
                              color: cs.surfaceContainerHigh,
                              child: Center(
                                child: SizedBox(
                                  width: 26,
                                  height: 26,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: cs.primary.withValues(alpha: 0.65),
                                  ),
                                ),
                              ),
                            );
                          },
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
