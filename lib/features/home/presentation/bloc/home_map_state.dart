part of "home_map_bloc.dart";

sealed class HomeMapState extends Equatable {
  const HomeMapState();

  @override
  List<Object?> get props => [];
}

final class HomeMapInitial extends HomeMapState {
  const HomeMapInitial();
}

final class HomeMapLoading extends HomeMapState {
  const HomeMapLoading();
}

final class HomeMapFailure extends HomeMapState {
  const HomeMapFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

final class HomeMapReady extends HomeMapState {
  const HomeMapReady({required this.postos, this.selected});

  final List<PostoSaude> postos;
  final PostoSaude? selected;

  HomeMapReady copyWith({
    List<PostoSaude>? postos,
    PostoSaude? selected,
    bool clearSelected = false,
  }) {
    return HomeMapReady(
      postos: postos ?? this.postos,
      selected: clearSelected ? null : (selected ?? this.selected),
    );
  }

  @override
  List<Object?> get props => [postos, selected];
}
