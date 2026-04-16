import "package:equatable/equatable.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:prototype_health_center/features/appointments/domain/use_cases/agendar_consulta_use_case.dart";
import "package:prototype_health_center/features/home/domain/entities/posto_saude.dart";

class AppointmentBookingState extends Equatable {
  const AppointmentBookingState({
    required this.posto,
    this.dataSelecionada,
    this.horarioSelecionado,
    this.loading = false,
    this.sucesso = false,
    this.erro,
  });

  final PostoSaude posto;
  final DateTime? dataSelecionada;
  final String? horarioSelecionado;
  final bool loading;
  final bool sucesso;
  final String? erro;

  bool get podeConfirmar =>
      dataSelecionada != null &&
      horarioSelecionado != null &&
      !loading &&
      !sucesso;

  AppointmentBookingState copyWith({
    DateTime? dataSelecionada,
    String? horarioSelecionado,
    bool? loading,
    bool? sucesso,
    String? erro,
    bool clearErro = false,
    bool clearHorario = false,
  }) {
    return AppointmentBookingState(
      posto: posto,
      dataSelecionada: dataSelecionada ?? this.dataSelecionada,
      horarioSelecionado: clearHorario
          ? null
          : (horarioSelecionado ?? this.horarioSelecionado),
      loading: loading ?? this.loading,
      sucesso: sucesso ?? this.sucesso,
      erro: clearErro ? null : (erro ?? this.erro),
    );
  }

  @override
  List<Object?> get props => [
    posto,
    dataSelecionada,
    horarioSelecionado,
    loading,
    sucesso,
    erro,
  ];
}

class AppointmentBookingCubit extends Cubit<AppointmentBookingState> {
  AppointmentBookingCubit({
    required AgendarConsultaUseCase agendarConsulta,
    required PostoSaude posto,
  }) : _agendarConsulta = agendarConsulta,
       super(AppointmentBookingState(posto: posto));

  final AgendarConsultaUseCase _agendarConsulta;

  /// Horários exibidos após escolher a data (dados da unidade).
  List<String> get horariosDisponiveis => const [
    "08:00",
    "08:40",
    "09:20",
    "10:00",
    "14:00",
    "14:40",
    "15:20",
  ];

  void definirData(DateTime data) {
    emit(
      state.copyWith(
        dataSelecionada: DateTime(data.year, data.month, data.day),
        clearHorario: true,
        clearErro: true,
      ),
    );
  }

  void definirHorario(String horario) {
    emit(state.copyWith(horarioSelecionado: horario, clearErro: true));
  }

  Future<void> confirmar() async {
    final data = state.dataSelecionada;
    final hora = state.horarioSelecionado;
    if (data == null || hora == null) return;

    emit(state.copyWith(loading: true, clearErro: true));
    try {
      final partes = hora.split(":");
      final h = int.parse(partes[0]);
      final m = int.parse(partes[1]);
      final dataHora = DateTime(data.year, data.month, data.day, h, m);
      await _agendarConsulta(
        postoId: state.posto.id,
        nomePosto: state.posto.nome,
        dataHora: dataHora,
      );
      emit(state.copyWith(loading: false, sucesso: true));
    } catch (_) {
      emit(
        state.copyWith(
          loading: false,
          erro: "Não foi possível concluir o agendamento. Tente novamente.",
        ),
      );
    }
  }
}
