import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";

/// Fotos locais em [assets/images/] — uma por unidade de forma estável (hash do id).
const List<String> _kPostoFotosAssets = [
  "assets/images/1.jpeg",
  "assets/images/2.jpg",
  "assets/images/3.jpeg",
  "assets/images/4.jpg",
  "assets/images/5.jpg",
  "assets/images/6.webp",
];

/// Caminho de asset da foto da unidade (para [Image.asset]).
String postoFotoAssetPath(PostoSaude posto) {
  final i = posto.id.hashCode.abs() % _kPostoFotosAssets.length;
  return _kPostoFotosAssets[i];
}
