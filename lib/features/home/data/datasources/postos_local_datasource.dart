import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";

/// Fonte de dados local em memória — coordenadas na região urbana de Parnaíba (PI).
/// Substituível por API ou JSON futuramente.
class PostosLocalDataSource {
  static final List<PostoSaude> _postos = [
    const PostoSaude(
      id: "ubs-1",
      nome: "UBS Centro — PSF I",
      bairro: "Centro",
      endereco: "Av. Nossa Senhora de Fátima, s/n — Centro, Parnaíba (PI)",
      latitude: -2.9039,
      longitude: -41.7746,
    ),
    const PostoSaude(
      id: "ubs-29",
      nome: "UBS Centro — PSF II",
      bairro: "Centro",
      endereco: "Rua Guanabara, 112 — Centro, Parnaíba (PI)",
      latitude: -2.9026,
      longitude: -41.7731,
    ),
    const PostoSaude(
      id: "ubs-30",
      nome: "UBS Praça da Matriz",
      bairro: "Centro",
      endereco: "Praça da Matriz, s/n — Centro, Parnaíba (PI)",
      latitude: -2.9058,
      longitude: -41.7764,
    ),
    const PostoSaude(
      id: "ubs-2",
      nome: "UBS Reis Veloso",
      bairro: "Reis Veloso",
      endereco:
          "Rua Coelho Rodrigues, próximo ao mercado — Reis Veloso, Parnaíba (PI)",
      latitude: -2.9186,
      longitude: -41.7694,
    ),
    const PostoSaude(
      id: "ubs-3",
      nome: "UBS São José",
      bairro: "São José",
      endereco: "Av. São Francisco — São José, Parnaíba (PI)",
      latitude: -2.9124,
      longitude: -41.7833,
    ),
    const PostoSaude(
      id: "ubs-4",
      nome: "UBS Santa Maria",
      bairro: "Santa Maria",
      endereco: "Rua Joaquim Nunes — Santa Maria, Parnaíba (PI)",
      latitude: -2.8975,
      longitude: -41.7808,
    ),

    const PostoSaude(
      id: "ubs-7",
      nome: "UBS São Benedito",
      bairro: "São Benedito",
      endereco: "Av. Principal — São Benedito, Parnaíba (PI)",
      latitude: -2.9088,
      longitude: -41.7589,
    ),
    const PostoSaude(
      id: "ubs-8",
      nome: "UBS João XXIII",
      bairro: "João XXIII",
      endereco: "Rua das Flores — João XXIII, Parnaíba (PI)",
      latitude: -2.9245,
      longitude: -41.7721,
    ),
    const PostoSaude(
      id: "ubs-9",
      nome: "UBS Santa Luzia",
      bairro: "Santa Luzia",
      endereco: "Praça da Igreja — Santa Luzia, Parnaíba (PI)",
      latitude: -2.9163,
      longitude: -41.7888,
    ),

    const PostoSaude(
      id: "ubs-11",
      nome: "UBS Rodoviária — PSF III",
      bairro: "Rodoviária",
      endereco: "Próx. Terminal Rodoviário — Parnaíba (PI)",
      latitude: -2.8978,
      longitude: -41.7684,
    ),

    const PostoSaude(
      id: "ubs-13",
      nome: "UBS Porto das Barcas",
      bairro: "Porto",
      endereco: "Orla do Porto — Parnaíba (PI)",
      latitude: -2.9067,
      longitude: -41.7534,
    ),
    const PostoSaude(
      id: "ubs-14",
      nome: "UBS Petecas",
      bairro: "Petecas",
      endereco: "Rua Principal — Petecas, Parnaíba (PI)",
      latitude: -2.9312,
      longitude: -41.7638,
    ),

    const PostoSaude(
      id: "ubs-16",
      nome: "UBS São Francisco",
      bairro: "São Francisco",
      endereco: "Av. Beira-Mar — São Francisco, Parnaíba (PI)",
      latitude: -2.9129,
      longitude: -41.7512,
    ),

    const PostoSaude(
      id: "ubs-19",
      nome: "UBS Primavera",
      bairro: "Primavera",
      endereco: "Conjunto Primavera — Parnaíba (PI)",
      latitude: -2.9288,
      longitude: -41.7812,
    ),
    const PostoSaude(
      id: "ubs-20",
      nome: "UBS Vila São José",
      bairro: "Vila São José",
      endereco: "Rua da Escola — Vila São José, Parnaíba (PI)",
      latitude: -2.9144,
      longitude: -41.7748,
    ),
    const PostoSaude(
      id: "ubs-21",
      nome: "UBS Expedito Resende",
      bairro: "Expedito Resende",
      endereco: "Av. Expedito Resende — Parnaíba (PI)",
      latitude: -2.8998,
      longitude: -41.7567,
    ),
    const PostoSaude(
      id: "ubs-22",
      nome: "UBS Beira Rio",
      bairro: "Beira Rio",
      endereco: "Margem do Rio Igaraçu — Beira Rio, Parnaíba (PI)",
      latitude: -2.9221,
      longitude: -41.7695,
    ),
    const PostoSaude(
      id: "ubs-23",
      nome: "UBS Tabuleta",
      bairro: "Tabuleta",
      endereco: "Rua da Tabuleta — Tabuleta, Parnaíba (PI)",
      latitude: -2.9076,
      longitude: -41.7856,
    ),

    const PostoSaude(
      id: "ubs-25",
      nome: "UBS Boa Vista",
      bairro: "Boa Vista",
      endereco: "Rua Boa Vista — Boa Vista, Parnaíba (PI)",
      latitude: -2.9198,
      longitude: -41.7581,
    ),

    const PostoSaude(
      id: "ubs-27",
      nome: "UBS Caiçara",
      bairro: "Caiçara",
      endereco: "Rua da Praia — Caiçara, Parnaíba (PI)",
      latitude: -2.9103,
      longitude: -41.7489,
    ),
    const PostoSaude(
      id: "ubs-28",
      nome: "UBS Maranhão Novo",
      bairro: "Maranhão Novo",
      endereco: "Conjunto Maranhão Novo — Parnaíba (PI)",
      latitude: -2.9335,
      longitude: -41.7764,
    ),
  ];

  Future<List<PostoSaude>> fetchPostos() async => List.unmodifiable(_postos);
}
