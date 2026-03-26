import '../repository/auth_repository.dart';
import '../../data/models/response.dart';

class FetchUserDetailsUseCase {
  final AuthRepository repository;

  FetchUserDetailsUseCase(this.repository);

  Future<UserDetailsResponse> call(String token) {
    return repository.fetchUserDetails(token);
  }
}
