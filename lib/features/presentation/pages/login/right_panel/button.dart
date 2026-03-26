import 'package:design_kit/design_kit.dart';
import 'package:design_kit/design_kit/src/primary_button/button_widget.dart';
import 'package:design_kit/design_kit/src/primary_button/button_widget_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../features/presentation/providers/app_providers.dart';
import '../../../../../features/presentation/providers/otp_controller.dart';
import '../../../../../features/presentation/providers/whatsapp_controller.dart';
import '../../dashboard/dashboard_page.dart';
import 'whatsapp_dialog.dart';

class ButtonSection extends ConsumerWidget {
  final bool isMobileValid;
  final bool isIdentifyValid;
  final bool isAmountValid;
  final bool isConsentChecked;
  final String phoneNumber;
  final String identifyValue;

  const ButtonSection({
    super.key,
    required this.isMobileValid,
    required this.isIdentifyValid,
    required this.isAmountValid,
    required this.isConsentChecked,
    required this.phoneNumber,
    required this.identifyValue,
  });

  bool get _isEnabled =>
      isMobileValid && isIdentifyValid && isAmountValid && isConsentChecked;

  String _formatIdentifyValue(String value) {
    return value;
  }

  String _maskPhone(String phone) {
    if (phone.length >= 4) {
      return '${'X' * (phone.length - 4)}${phone.substring(phone.length - 4)}';
    }
    return phone;
  }

  Future<void> _onLoginPressed(BuildContext context, WidgetRef ref) async {
    final authState = ref.read(authControllerProvider);
    final journeyId = authState.value?.journeyId;

    if (journeyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Session not ready. Please wait.")),
      );
      return;
    }

    final formattedValue = _formatIdentifyValue(identifyValue);
    final isDob = identifyValue.contains('/');
    final pan = isDob ? '' : formattedValue;
    final dob = isDob ? formattedValue : '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final identifyResponse = await ref
          .read(identifyUserUseCaseProvider)
          .call(phoneNumber, pan, dob);
      Navigator.pop(context); // pop loading

      if (identifyResponse.status == "USER_NOT_FOUND") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("User not found. Please check your details."),
          ),
        );
        return;
      }

      if (identifyResponse.whatsappBanking == "ENABLED") {
        final identifyToken = identifyResponse.identifyToken!;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogCtx) => WhatsAppDialogWidget(
            onAuthenticate: () {
              Navigator.pop(dialogCtx);
              ref
                  .read(whatsappControllerProvider.notifier)
                  .initWhatsappFlow(
                    journeyId: journeyId,
                    identifyToken: identifyToken,
                  );
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const _WhatsappPollingListener(),
              );
            },
            onGetOtp: () {
              Navigator.pop(dialogCtx);
              _onOtpFallbackPressed(context, ref);
            },
          ),
        );
      } else {
        _onOtpFallbackPressed(context, ref);
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Something went wrong.")));
    }
  }

  void _onOtpFallbackPressed(BuildContext context, WidgetRef ref) {
    final authState = ref.read(authControllerProvider);
    final journeyId = authState.value?.journeyId;

    if (journeyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Session not ready. Please wait.")),
      );
      return;
    }

    final formattedValue = _formatIdentifyValue(identifyValue);
    final isDob = identifyValue.contains('/');

    // Call OTP flow
    ref
        .read(otpControllerProvider.notifier)
        .startOtpFlow(
          phoneNumber: phoneNumber,
          pan: isDob ? '' : formattedValue,
          dob: isDob ? formattedValue : '',
          journeyId: journeyId,
        );

    // Show OTP dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _OtpDialogListener(
          phoneHint: _maskPhone(phoneNumber),
          journeyId: journeyId,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        ButtonWidget(
          buttonWidgetInfo: ButtonWidgetInfo(
            buttonText: "Login ",
            height: 50,
            width: 200,
            borderRadius: 12,
            backgroundColor: _isEnabled
                ? const Color(0xFF1C3FCA)
                : Colors.grey.shade400,
            textColor: Colors.white,
            onPressed: _isEnabled ? () => _onLoginPressed(context, ref) : null,
          ),
        ),
        const SizedBox(height: 16),
        if (_isEnabled)
          GestureDetector(
            onTap: () => _onOtpFallbackPressed(context, ref),
            child: const Text(
              "Having trouble? Verify with OTP",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF1C3FCA),
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}

class _OtpDialogListener extends ConsumerWidget {
  final String phoneHint;
  final String journeyId;

  const _OtpDialogListener({required this.phoneHint, required this.journeyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otpState = ref.watch(otpControllerProvider);

    // Auto-close dialog on success
    if (otpState.status == OtpStatus.validated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DashboardPage(sessionToken: "dummy_jwt_token"),
          ),
        );
      });
    }

    final isLoading =
        otpState.status == OtpStatus.loading ||
        otpState.status == OtpStatus.validating;

    return OtpDialogWidget(
      otpDialogWidgetInfo: OtpDialogWidgetInfo(
        phoneHint: phoneHint,
        secondsLeft: otpState.secondsLeft,
        isLoading: isLoading,
        errorMessage: otpState.errorMessage,
        onSubmit: (otp) {
          ref
              .read(otpControllerProvider.notifier)
              .submitOtp(otp: otp, journeyId: journeyId);
        },
        onResend: () {
          ref.read(otpControllerProvider.notifier).resendOtp(journeyId);
        },
        onClose: () {
          ref.read(otpControllerProvider.notifier).reset();
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _WhatsappPollingListener extends ConsumerWidget {
  const _WhatsappPollingListener();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wpState = ref.watch(whatsappControllerProvider);

    if (wpState.status == WhatsappStatus.validated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Navigator.canPop(context)) Navigator.pop(context); // close dialog
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DashboardPage(sessionToken: "dummy_jwt_token"),
          ),
        );
      });
    } else if (wpState.status == WhatsappStatus.error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(wpState.errorMessage ?? "WhatsApp Auth Failed"),
            backgroundColor: Colors.red,
          ),
        );
      });
    }

    return AlertDialog(
      title: const Text("Approve Login in WhatsApp"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            "We've sent an approval request to your WhatsApp. Please approve it to continue.",
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            ref.read(whatsappControllerProvider.notifier).reset();
            Navigator.pop(context);
          },
          child: const Text("Cancel"),
        ),
      ],
    );
  }
}
