import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../domain/usecases/fetch_session_usecase.dart';
import '../../domain/usecases/generate_qr_usecase.dart';
import '../../data/models/response.dart';
import 'app_providers.dart';

class QrController extends StateNotifier<AsyncValue<GenerateQrResponse?>> {
  final GenerateQrUseCase generateQrUseCase;
  final SessionFetchUseCase sessionFetchUseCase;
  final Ref ref;

  Timer? _pollingTimer;
  bool isAuthenticated = false;

  QrController(
    this.generateQrUseCase,
    this.sessionFetchUseCase,
    this.ref,
  ) : super(const AsyncData(null));

  // Generate QR
  Future<void> generateQr(String journeyId) async {
    if (isAuthenticated) return; // dont generate if already authenticated 
    try {
      ref.read(qrAuthRejectedProvider.notifier).state = false;
      state = const AsyncLoading();

      final response = await generateQrUseCase.call(journeyId);

      print("QR ID: ${response.qrId}");

      state = AsyncData(response);

    
      _startPolling(
        qrId: response.qrId,
        journeyId: journeyId,
      );
    } catch (e) {
      print("QR ERROR: $e");
      state = AsyncError(e, StackTrace.current);
    }
  }


  void _startPolling({
    required String qrId,
    required String journeyId,
  }) {
    if (isAuthenticated) return; // dont  polling if already authenticated
    print("Start polling...");

    _pollingTimer?.cancel();

    _pollingTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (isAuthenticated) {
        timer.cancel();
        return;
      }
      try {
        final response =
            await sessionFetchUseCase.call(qrId, journeyId);

        print(" Status: ${response.status}");

 
        if (response.status == "PENDING") {
          return;
        }


        if (response.status == "APPROVED") {
          print(" LOGIN SUCCESS: ${response.token}");

          timer.cancel();
          _pollingTimer?.cancel(); 

          isAuthenticated = true;
       
          ref.read(qrAuthSuccessProvider.notifier).state = true;
          
      
          state = AsyncData(state.value); 
          return;
        }

    
        if (response.status == "REJECTED") {
          print(" Login Rejected");
          timer.cancel();
          _pollingTimer?.cancel();
          ref.read(qrAuthRejectedProvider.notifier).state = true;
          return;
        }

     
        if (response.status == "EXPIRED") {
          print("QR Expired");
          timer.cancel();
          return;
        }
      } catch (e) {
        print("POLLING ERROR: $e");
      
        if (isAuthenticated) {
          timer.cancel();
        }
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}
