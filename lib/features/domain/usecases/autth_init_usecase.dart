import '../repository/auth_repository.dart';
import '../../data/models/response.dart';

class AuthInitUseCase {
  final AuthRepository repository;

  AuthInitUseCase(this.repository);

  Future<AuthInitResponse> call() {
    return repository.initAuth();
  }
}



