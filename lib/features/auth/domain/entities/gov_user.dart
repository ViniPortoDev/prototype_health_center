import "package:equatable/equatable.dart";

class GovUser extends Equatable {
  const GovUser({
    required this.nome,
    required this.cpfMascara,
    required this.email,
    required this.endereco,
    required this.bairro,
    required this.cidadeUf,
  });

  final String nome;
  final String cpfMascara;
  final String email;
  final String endereco;
  final String bairro;
  final String cidadeUf;

  @override
  List<Object?> get props => [
    nome,
    cpfMascara,
    email,
    endereco,
    bairro,
    cidadeUf,
  ];
}
