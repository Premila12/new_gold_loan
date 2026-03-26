import 'package:dio/dio.dart';
import '../../../core/constants/constants/api_endpoints.dart';
import '../models/response.dart';

class AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSource(this.dio);

  Future<AuthInitResponse> initAuth() async {
    final response = await dio.post(
      ApiEndpoints.authInit,
      options: Options(
        headers: {
          "journeyName": "LOGIN",
        },
      ),
    );

    print("AUTH INIT RESPONSE: ${response.data}");//debug

    return AuthInitResponse.fromJson(response.data);
  }

  Future<GenerateQrResponse> generateQr({
  required String journeyId,
}) async {
  print("Calling QR GENERATE API...");

  final response = await dio.post(
    ApiEndpoints.qrGenerate,
    data: {
      "journeyId": journeyId,
      "journeyName": "LOGIN",
      "deviceId": "device-123",
    },
  );

  print("QR RESPONSE: ${response.data}");

  return GenerateQrResponse.fromJson(response.data);
}
  //session Fetch 
  Future<SessionFetchResponse> fetchSession({
  required String authId,
  required String journeyId,
}) async {
  print("Polling session...");

  final response = await dio.post(
    ApiEndpoints.sessionFetch,
    data: {
      "authId": authId,
      "journeyId": journeyId,
    },
  );

  print("SESSION RESPONSE: ${response.data}");

  return SessionFetchResponse.fromJson(response.data);
}

  // Identify User
  Future<UserIdentifyResponse> identifyUser({
    required String phoneNumber,
    required String pan,
    required String dob,
  }) async {
    print("Calling USER IDENTIFY API...");

    final Map<String, dynamic> requestData = {
      "phoneNumber": phoneNumber,
    };

    if (pan.isNotEmpty) {
      requestData["pan"] = pan;
    }
    
    if (dob.isNotEmpty) {
      requestData["dob"] = dob;
    }

    final response = await dio.post(
      ApiEndpoints.userIdentify,
      data: requestData,
    );

    print("IDENTIFY RESPONSE: ${response.data}");

    return UserIdentifyResponse.fromJson(response.data);
  }

  // OTP Init
  Future<OtpInitResponse> initOtp({
    required String journeyId,
    required String identifyToken,
  }) async {
    print("📡 Calling OTP INIT API...");

    final response = await dio.post(
      ApiEndpoints.otpInit,
      data: {
        "journeyId": journeyId,
        "identifyToken": identifyToken,
      },
    );

    print("OTP INIT RESPONSE: ${response.data}");

    return OtpInitResponse.fromJson(response.data);
  }

  // OTP Validate
  Future<OtpValidateResponse> validateOtp({
    required String sessionToken,
    required String journeyId,
    required String otp,
  }) async {
    print("Calling OTP VALIDATE API...");

    final response = await dio.post(
      ApiEndpoints.otpValidate,
      data: {
        "sessionToken": sessionToken,
        "journeyId": journeyId,
        "otp": otp,
      },
    );

    print(" OTP VALIDATE RESPONSE: ${response.data}");

    return OtpValidateResponse.fromJson(response.data);
  }

  // WhatsApp Init
  Future<WhatsappInitResponse> initWhatsapp({
    required String journeyId,
    required String identifyToken,
  }) async {
    print("Calling WHATSAPP INIT API...");

    final response = await dio.post(
      '/api/v1/auth/whatsapp/init',
      data: {
        "journeyId": journeyId,
        "identifyToken": identifyToken,
      },
    );

    print("WHATSAPP INIT RESPONSE: ${response.data}");

    return WhatsappInitResponse.fromJson(response.data);
  }

  // Fetch User Details
  Future<UserDetailsResponse> fetchUserDetails({required String token}) async {
    print("Calling USER DETAILS FETCH API...");

    final response = await dio.post(
      '/api/v1/user/details/fetch',
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );

    print("USER DETAILS RESPONSE: ${response.data}");
    return UserDetailsResponse.fromJson(response.data);
  }
}






















