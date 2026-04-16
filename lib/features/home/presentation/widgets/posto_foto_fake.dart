import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";

/// URL de foto por unidade (picsum.photos — trocar por asset ou API quando houver).
String postoFotoUrlFake(
  PostoSaude posto, {
  int width = 900,
  int height = 520,
}) =>
    "https://picsum.photos/seed/${Uri.encodeComponent(posto.id)}/$width/$height";
