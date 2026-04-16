import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:google_maps_flutter/google_maps_flutter.dart";
import "package:prototype_health_center/core/widgets/feature_page_scaffold.dart";
import "package:prototype_health_center/features/auth/domain/entities/gov_user.dart";
import "package:prototype_health_center/features/auth/domain/use_cases/get_current_gov_user_use_case.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/presentation/bloc/home_map_bloc.dart";

/// Centro urbano de Parnaíba (PI) — delta do Rio Igaraçu / litoral piauiense.
const LatLng _kInitialCenter = LatLng(-2.9050, -41.7765);
const double _kInitialZoom = 14.0;

/// Mapa em tela cheia (aba central destacada na bottom bar).
class HomeMapPage extends StatefulWidget {
  const HomeMapPage({super.key});

  @override
  State<HomeMapPage> createState() => _HomeMapPageState();
}

class _HomeMapPageState extends State<HomeMapPage> {
  GoogleMapController? _mapController;

  @override
  void dispose() {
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
                    "Carregando mapa…",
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
        final markers = _buildMarkers(state.postos, usuario, bloc);
        final mapBottomPadding =
            kMainShellFloatingNavOverlay +
            MediaQuery.paddingOf(context).bottom -
            100;

        return Scaffold(
          backgroundColor: cs.surfaceContainerLowest,
          body: GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _kInitialCenter,
              zoom: _kInitialZoom,
            ),
            markers: markers,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: true,
            mapToolbarEnabled: false,
            padding: EdgeInsets.only(bottom: mapBottomPadding, right: 10),
            onMapCreated: (c) => _mapController = c,
          ),
        );
      },
    );
  }
}
