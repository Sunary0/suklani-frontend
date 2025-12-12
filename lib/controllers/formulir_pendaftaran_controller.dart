import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/jamaah.dart';
import '../models/paket_umroh.dart';
import '../models/agen.dart';
import '../services/model_service.dart';

/// ============================================================
/// 🔹 STATE MODEL
/// ============================================================
class FormulirPendaftaranState {
  final bool isLoading;
  final String? error;
  final List<PaketUmroh> paketList;
  final List<Agen> agenList;
  final PaketUmroh? selectedPaket;
  final Agen? selectedAgen;
  final String sumberPendaftaran;
  final File? fotoKtp;
  final File? pasFoto;

  const FormulirPendaftaranState({
    this.isLoading = false,
    this.error,
    this.paketList = const [],
    this.agenList = const [],
    this.selectedPaket,
    this.selectedAgen,
    this.sumberPendaftaran = 'umum',
    this.fotoKtp,
    this.pasFoto,
  });

  FormulirPendaftaranState copyWith({
    bool? isLoading,
    String? error,
    List<PaketUmroh>? paketList,
    List<Agen>? agenList,
    PaketUmroh? selectedPaket,
    Agen? selectedAgen,
    String? sumberPendaftaran,
    File? fotoKtp,
    File? pasFoto,
  }) {
    return FormulirPendaftaranState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      paketList: paketList ?? this.paketList,
      agenList: agenList ?? this.agenList,
      selectedPaket: selectedPaket ?? this.selectedPaket,
      selectedAgen: selectedAgen ?? this.selectedAgen,
      sumberPendaftaran: sumberPendaftaran ?? this.sumberPendaftaran,
      fotoKtp: fotoKtp ?? this.fotoKtp,
      pasFoto: pasFoto ?? this.pasFoto,
    );
  }
}

/// ============================================================
/// 🔹 CONTROLLER PROVIDER
/// ============================================================
final formulirPendaftaranProvider = StateNotifierProvider<
    FormulirPendaftaranController, FormulirPendaftaranState>(
  (ref) => FormulirPendaftaranController(),
);

/// ============================================================
/// 🔹 CONTROLLER CLASS
/// ============================================================
class FormulirPendaftaranController
    extends StateNotifier<FormulirPendaftaranState> {
  FormulirPendaftaranController() : super(const FormulirPendaftaranState()) {
    _initData();
  }

  // ============================================================
  // 🔸 INIT
  // ============================================================
  Future<void> _initData() async {
    try {
      state = state.copyWith(isLoading: true);

      final paketList = await ModelService.fetchList<PaketUmroh>(
        PaketUmroh.fromJson,
        PaketUmroh().endpoint,
      );

      final agenList = await ModelService.fetchList<Agen>(
        Agen.fromJson,
        Agen().endpoint,
      );

      state = state.copyWith(
        isLoading: false,
        paketList: paketList,
        agenList: agenList,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // ============================================================
  // 🔸 ACTIONS
  // ============================================================
  void selectPaket(PaketUmroh? paket) {
    state = state.copyWith(selectedPaket: paket);
  }

  void selectAgen(Agen? agen) {
    state = state.copyWith(selectedAgen: agen);
  }

  void selectSumber(String? sumber) {
    if (sumber == null) return;
    state = state.copyWith(sumberPendaftaran: sumber);
  }

  void setFotoKtp(File? file) {
    state = state.copyWith(fotoKtp: file);
  }

  void setPasFoto(File? file) {
    state = state.copyWith(pasFoto: file);
  }

  // ============================================================
  // 🔸 SUBMIT (CREATE / UPDATE)
  // ============================================================
  Future<bool> submit(Jamaah jamaah) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      Jamaah? result;

      if (jamaah.id == null) {
        // CREATE
        result = await ModelService.create<Jamaah>(
          jamaah,
          Jamaah.fromJson,
        );
      } else {
        // UPDATE
        result = await ModelService.update<Jamaah>(
          jamaah,
          Jamaah.fromJson,
        );
      }

      state = state.copyWith(isLoading: false);

      return result != null;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}
