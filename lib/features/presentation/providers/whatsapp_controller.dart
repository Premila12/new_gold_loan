import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../domain/usecases/whatsapp_init_usecase.dart';
import '../../domain/usecases/fetch_session_usecase.dart';

enum WhatsappStatus { idle, loading, initiated, validated, error }

class WhatsappState {
  final WhatsappStatus status;
  final String? sessionToken;
  final String? errorMessage;

  const WhatsappState({
    this.status = WhatsappStatus.idle,
    this.sessionToken,
    this.errorMessage,
  });

  WhatsappState copyWith({
    WhatsappStatus? status,
    String? sessionToken,
    String? errorMessage,
  }) {
    return WhatsappState(
      status: status ?? this.status,
      sessionToken: sessionToken ?? this.sessionToken,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class WhatsappController extends StateNotifier<WhatsappState> {
  final WhatsappInitUseCase whatsappInitUseCase;
  final SessionFetchUseCase sessionFetchUseCase; // Unified session endpoint
  
  Timer? _pollTimer;

  WhatsappController({
    required this.whatsappInitUseCase,
    required this.sessionFetchUseCase,
  }) : super(const WhatsappState());

  Future<void> initWhatsappFlow({
    required String journeyId,
    required String identifyToken,
  }) async {
    state = state.copyWith(status: WhatsappStatus.loading, errorMessage: null);

    try {
      print("💬 Starting WhatsApp Auth Init...");
      final response = await whatsappInitUseCase.call(journeyId, identifyToken);

      if (response.status == "INITIATED" || response.status == "SUCCESS" || response.sessionToken != null) {
        state = state.copyWith(
          status: WhatsappStatus.initiated,
          sessionToken: response.sessionToken,
        );
        _startPolling(journeyId: journeyId, sessionToken: response.sessionToken!);
      } else {
        state = state.copyWith(
          status: WhatsappStatus.error,
          errorMessage: "Failed to initiate WhatsApp Auth",
        );
      }
    } catch (e) {
      print("❌ WhatsApp Init Error: $e");
      state = state.copyWith(
        status: WhatsappStatus.error,
        errorMessage: "Something went wrong.",
      );
    }
  }

  void _startPolling({required String journeyId, required String sessionToken}) {
    _pollTimer?.cancel();
    
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final response = await sessionFetchUseCase.call(sessionToken, journeyId);
        
        // Polling response: PENDING, APPROVED, REJECTED, EXPIRED
        if (response.status == "APPROVED" || response.status == "VALIDATED") {
          timer.cancel();
          state = state.copyWith(status: WhatsappStatus.validated);
        } else if (response.status == "REJECTED" || response.status == "EXPIRED") {
          timer.cancel();
          state = state.copyWith(
            status: WhatsappStatus.error,
            errorMessage: "WhatsApp authentication ${response.status.toLowerCase()}.",
          );
        }
      } catch (e) {
        // Just continue polling, or stop on too many errors
      }
    });
  }

  void reset() {
    _pollTimer?.cancel();
    state = const WhatsappState();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
