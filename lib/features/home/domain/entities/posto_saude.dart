import "package:equatable/equatable.dart";

class PostoSaude extends Equatable {
  const PostoSaude({
    required this.id,
    required this.nome,
    required this.bairro,
    required this.endereco,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String nome;
  final String bairro;
  final String endereco;
  final double latitude;
  final double longitude;

  bool atendeBairro(String bairroSelecionado) => bairro == bairroSelecionado;

  @override
  List<Object?> get props => [id, nome, bairro, endereco, latitude, longitude];
}
