import "package:equatable/equatable.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";
import "package:prototype_health_center/features/home/domain/use_cases/get_postos_use_case.dart";

part "home_map_event.dart";
part "home_map_state.dart";

class HomeMapBloc extends Bloc<HomeMapEvent, HomeMapState> {
  HomeMapBloc({required GetPostosUseCase getPostosUseCase})
    : _getPostosUseCase = getPostosUseCase,
      super(const HomeMapInitial()) {
    on<HomeMapStarted>(_onStarted);
    on<HomeMapPostoSelected>(_onPostoSelected);
    on<HomeMapSelectionCleared>(_onSelectionCleared);
  }

  final GetPostosUseCase _getPostosUseCase;

  Future<void> _onStarted(
    HomeMapStarted event,
    Emitter<HomeMapState> emit,
  ) async {
    emit(const HomeMapLoading());
    try {
      final postos = await _getPostosUseCase();
      emit(HomeMapReady(postos: postos));
    } catch (_) {
      emit(
        const HomeMapFailure(message: "Não foi possível carregar os postos."),
      );
    }
  }

  void _onPostoSelected(
    HomeMapPostoSelected event,
    Emitter<HomeMapState> emit,
  ) {
    final s = state;
    if (s is! HomeMapReady) return;
    final matches = s.postos.where((p) => p.id == event.postoId);
    if (matches.isEmpty) return;
    emit(s.copyWith(selected: matches.first));
  }

  void _onSelectionCleared(
    HomeMapSelectionCleared event,
    Emitter<HomeMapState> emit,
  ) {
    final s = state;
    if (s is! HomeMapReady) return;
    emit(s.copyWith(clearSelected: true));
  }
}
