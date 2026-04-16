part of "home_map_bloc.dart";

sealed class HomeMapEvent extends Equatable {
  const HomeMapEvent();

  @override
  List<Object?> get props => [];
}

final class HomeMapStarted extends HomeMapEvent {
  const HomeMapStarted();
}

final class HomeMapPostoSelected extends HomeMapEvent {
  const HomeMapPostoSelected(this.postoId);

  final String postoId;

  @override
  List<Object?> get props => [postoId];
}

final class HomeMapSelectionCleared extends HomeMapEvent {
  const HomeMapSelectionCleared();
}
