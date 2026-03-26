import '../repository/auth_repository.dart';
import '../../data/models/response.dart';

class WhatsappInitUseCase {
  final AuthRepository repository;

  WhatsappInitUseCase(this.repository);

  Future<WhatsappInitResponse> call(String journeyId, String identifyToken) {
    return repository.initWhatsapp(journeyId, identifyToken);
  }
}
