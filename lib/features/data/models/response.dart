class AuthInitResponse {
  final String journeyId;
  final String tokenType;
  final int expiresIn;

  AuthInitResponse({
    required this.journeyId,
    required this.tokenType,
    required this.expiresIn,
  });

  factory AuthInitResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];

    return AuthInitResponse(
      journeyId: data['journeyId'],
      tokenType: data['tokenType'],
      expiresIn: data['expiresIn'],
    );
  }
}
class GenerateQrResponse {
  final String qrId;
  final String qrBase64;

  GenerateQrResponse({
    required this.qrId,
    required this.qrBase64,
  });

  factory GenerateQrResponse.fromJson(Map<String, dynamic> json) {
    return GenerateQrResponse(
      qrId: json['data']['qrId'],
      qrBase64: json['qrBase64'],
    );
  }
}
class SessionFetchResponse {
  final String status;
  final String? token;

  SessionFetchResponse({
    required this.status,
    this.token,
  });

  factory SessionFetchResponse.fromJson(Map<String, dynamic> json) {
    return SessionFetchResponse(
      status: json['status'],
      token: json['token'],
    );
  }
}

class UserIdentifyResponse {
  final String status;
  final String? identifyToken;
  final String? whatsappBanking;

  UserIdentifyResponse({
    required this.status,
    this.identifyToken,
    this.whatsappBanking,
  });

  factory UserIdentifyResponse.fromJson(Map<String, dynamic> json) {
    return UserIdentifyResponse(
      status: json['status'],
      identifyToken: json['identifyToken'],
      whatsappBanking: json['whatsappBanking'],
    );
  }
}

class OtpInitResponse {
  final String status;
  final String sessionToken;
  final int expiresAt;
  final int journeyExpiresAt;

  OtpInitResponse({
    required this.status,
    required this.sessionToken,
    required this.expiresAt,
    required this.journeyExpiresAt,
  });

  factory OtpInitResponse.fromJson(Map<String, dynamic> json) {
    return OtpInitResponse(
      status: json['status'],
      sessionToken: json['sessionToken'],
      expiresAt: json['expiresAt'],
      journeyExpiresAt: json['journeyExpiresAt'],
    );
  }
}

class OtpValidateResponse {
  final String status;

  OtpValidateResponse({required this.status});

  factory OtpValidateResponse.fromJson(Map<String, dynamic> json) {
    return OtpValidateResponse(status: json['status']);
  }
}

class WhatsappInitResponse {
  final String status;
  final String? sessionToken;
  final int? expiresAt;

  WhatsappInitResponse({
    required this.status,
    this.sessionToken,
    this.expiresAt,
  });

  factory WhatsappInitResponse.fromJson(Map<String, dynamic> json) {
    return WhatsappInitResponse(
      status: json['status'],
      sessionToken: json['sessionToken'],
      expiresAt: json['expiresAt'],
    );
  }
}

class UserDetailsResponse {
  final String status;
  final int? customerId;
  final String? name;
  final String? phoneNumber;
  final String? dob;
  final String? pan;
  final String? whatsappBanking;

  UserDetailsResponse({
    required this.status,
    this.customerId,
    this.name,
    this.phoneNumber,
    this.dob,
    this.pan,
    this.whatsappBanking,
  });

  factory UserDetailsResponse.fromJson(Map<String, dynamic> json) {
    return UserDetailsResponse(
      status: json['status'] ?? "",
      customerId: json['customerId'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      dob: json['dob'],
      pan: json['pan'],
      whatsappBanking: json['whatsappBanking'],
    );
  }
}






















// class QrResponse {
//   final String qrId;
//   final String qrImage;

//   QrResponse({required this.qrId, required this.qrImage});

//   factory QrResponse.fromJson(Map<String, dynamic> json) {
//     final data = json['data'] ?? json;

//     return QrResponse(
//       qrId: data['qrId'] ?? "",
//       qrImage: data['deeplink'] ?? "",
//     );
//   }
// }

// class SessionResponse {
//   final String status;

//   SessionResponse({required this.status});

//   factory SessionResponse.fromJson(Map<String, dynamic> json) {
//   final data = json['data'] ?? json;

//   return SessionResponse(
//     status: data['sessionStatus'] ?? "",
//   );
// }
// }