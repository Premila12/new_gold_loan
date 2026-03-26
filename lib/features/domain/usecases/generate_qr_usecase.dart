import '../repository/auth_repository.dart';
import '../../data/models/response.dart';

class GenerateQrUseCase {
  final AuthRepository repository;

  GenerateQrUseCase(this.repository);

  Future<GenerateQrResponse> call(String journeyId) {
    return repository.generateQr(journeyId);
  }
}
