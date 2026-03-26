import '../../data/models/response.dart';

abstract class AuthRepository {
  //initauth
  Future<AuthInitResponse> initAuth();
  //qr
  Future<GenerateQrResponse> generateQr(String journeyId);
  //session
  Future<SessionFetchResponse> fetchSession(String authId, String journeyId);
  // user identify
  Future<UserIdentifyResponse> identifyUser(String phoneNumber, String pan, String dob);
  // otp init
  Future<OtpInitResponse> initOtp(String journeyId, String identifyToken);
  // otp validate
  Future<OtpValidateResponse> validateOtp(String sessionToken, String journeyId, String otp);
  // whatsapp init
  Future<WhatsappInitResponse> initWhatsapp(String journeyId, String identifyToken);
  // fetch user details
  Future<UserDetailsResponse> fetchUserDetails(String token);
}






// abstract class AuthRepository {
//   Future<AuthInitResponse> authInit();
//   Future<QrResponse> generateQr(String token);
//   Future<SessionResponse> fetchSession(String token, String qrId);
// }
