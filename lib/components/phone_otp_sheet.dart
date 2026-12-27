import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Callback returning `null` on success, or a user-facing error message.
typedef SendOtpCallback = Future<String?> Function(String phone);

/// Callback returning `null` on success (closes sheet), or an error message.
typedef VerifyOtpCallback = Future<String?> Function(String phone, String otp);

/// Centralized, theme-aware two-step bottom sheet for entering a 10-digit
/// Indian mobile number and verifying a 6-digit OTP.
///
/// Reused by both `AuthPage` (phone login) and `ProfileActionSheets`
/// (phone verification).
class PhoneOtpSheet extends StatefulWidget {
  const PhoneOtpSheet({
    super.key,
    required this.onSendOtp,
    required this.onVerifyOtp,
    this.initialPhone = '',
    this.initialOtp = '',
    this.phoneTitle = 'Continue with phone',
    this.phoneSubtitle =
        'Enter your 10-digit Indian mobile number to receive a verification OTP.',
    this.otpTitle = 'Enter 6-digit OTP',
    this.sendButtonLabel = 'Send OTP',
    this.verifyButtonLabel = 'Verify OTP',
    this.otpLength = 6,
    this.resendCountdownSeconds = 60,
  });

  final SendOtpCallback onSendOtp;
  final VerifyOtpCallback onVerifyOtp;
  final String initialPhone;
  final String initialOtp;
  final String phoneTitle;
  final String phoneSubtitle;
  final String otpTitle;
  final String sendButtonLabel;
  final String verifyButtonLabel;
  final int otpLength;
  final int resendCountdownSeconds;

  /// Presents the centralized phone + OTP bottom sheet.
  /// Returns the verified 10-digit phone number if completed, or `null` if dismissed.
  static Future<String?> show(
    BuildContext context, {
    required SendOtpCallback onSendOtp,
    required VerifyOtpCallback onVerifyOtp,
    String initialPhone = '',
    String initialOtp = '',
    String phoneTitle = 'Continue with phone',
    String phoneSubtitle =
        'Enter your 10-digit Indian mobile number to receive a verification OTP.',
    String otpTitle = 'Enter 6-digit OTP',
    String sendButtonLabel = 'Send OTP',
    String verifyButtonLabel = 'Verify OTP',
    int otpLength = 6,
    int resendCountdownSeconds = 60,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PhoneOtpSheet(
        onSendOtp: onSendOtp,
        onVerifyOtp: onVerifyOtp,
        initialPhone: initialPhone,
        initialOtp: initialOtp,
        phoneTitle: phoneTitle,
        phoneSubtitle: phoneSubtitle,
        otpTitle: otpTitle,
        sendButtonLabel: sendButtonLabel,
        verifyButtonLabel: verifyButtonLabel,
        otpLength: otpLength,
        resendCountdownSeconds: resendCountdownSeconds,
      ),
    );
  }

  @override
  State<PhoneOtpSheet> createState() => _PhoneOtpSheetState();
}

class _PhoneOtpSheetState extends State<PhoneOtpSheet> {
  late final TextEditingController _phoneCtrl;
  late final FocusNode _phoneFocusNode;
  late final List<TextEditingController> _otpCtrls;
  late final List<FocusNode> _otpFocusNodes;

  bool _showOtpStep = false;
  bool _isSubmitting = false;
  String? _phoneError;
  String? _otpError;
  int _secondsLeft = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    final initialDigits = widget.initialPhone.replaceAll(RegExp(r'\D'), '');
    _phoneCtrl = TextEditingController(
      text: initialDigits.length > 10
          ? initialDigits.substring(initialDigits.length - 10)
          : initialDigits,
    );
    _phoneFocusNode = FocusNode();

    final seedOtp = widget.initialOtp.replaceAll(RegExp(r'\D'), '');
    _otpCtrls = List.generate(widget.otpLength, (i) {
      return TextEditingController(text: i < seedOtp.length ? seedOtp[i] : '');
    });
    _otpFocusNodes = List.generate(widget.otpLength, (i) {
      return FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _otpCtrls[i].text.isEmpty &&
              i > 0) {
            _otpCtrls[i - 1].clear();
            _otpFocusNodes[i - 1].requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      );
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phoneCtrl.dispose();
    _phoneFocusNode.dispose();
    for (final c in _otpCtrls) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpValue => _otpCtrls.map((c) => c.text.trim()).join();

  String get _formattedTimer {
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _secondsLeft = widget.resendCountdownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        setState(() => _secondsLeft = 0);
        timer.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _fillOtpFromPaste(String digits, int startIndex) {
    var cursor = startIndex;
    for (var i = 0; i < digits.length && cursor < widget.otpLength; i++) {
      _otpCtrls[cursor].text = digits[i];
      _otpCtrls[cursor].selection = const TextSelection.collapsed(offset: 1);
      cursor++;
    }
    if (cursor < widget.otpLength) {
      _otpFocusNodes[cursor].requestFocus();
    } else {
      _otpFocusNodes.last.requestFocus();
    }
  }

  void _onOtpDigitChanged(int index, String raw) {
    if (_otpError != null) {
      setState(() => _otpError = null);
    }

    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      _otpCtrls[index].clear();
      return;
    }

    if (digits.length > 1) {
      // Handle pasted/autofilled multi-digit OTP cleanly.
      final targetStart = digits.length >= widget.otpLength ? 0 : index;
      _fillOtpFromPaste(digits, targetStart);
      return;
    }

    _otpCtrls[index].text = digits;
    _otpCtrls[index].selection = const TextSelection.collapsed(offset: 1);
    if (index < widget.otpLength - 1) {
      _otpFocusNodes[index + 1].requestFocus();
    }
  }

  Future<void> _handleSendOtp({bool isResend = false}) async {
    if (_isSubmitting) return;

    final phone = _phoneCtrl.text.trim();
    if (phone.length != 10) {
      setState(() {
        _phoneError =
            'Enter exact 10-digit mobile number (${phone.length}/10)';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _phoneError = null;
      _otpError = null;
    });

    final error = await widget.onSendOtp(phone);
    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (error != null && error.isNotEmpty) {
      setState(() {
        if (isResend) {
          _otpError = error;
        } else {
          _phoneError = error;
        }
      });
      return;
    }

    setState(() => _showOtpStep = true);
    _startResendTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final firstEmpty = _otpCtrls.indexWhere((c) => c.text.isEmpty);
      final target = firstEmpty == -1 ? widget.otpLength - 1 : firstEmpty;
      _otpFocusNodes[target].requestFocus();
    });
  }

  Future<void> _handleVerifyOtp() async {
    if (_isSubmitting) return;

    final phone = _phoneCtrl.text.trim();
    final otp = _otpValue;
    if (otp.length != widget.otpLength) {
      setState(() {
        _otpError = 'Enter the ${widget.otpLength}-digit OTP sent to +91 $phone';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _otpError = null;
    });

    final error = await widget.onVerifyOtp(phone, otp);
    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (error != null && error.isNotEmpty) {
      setState(() => _otpError = error);
      return;
    }

    Navigator.of(context).pop(phone);
  }

  void _changeNumber() {
    if (_isSubmitting) return;
    _resendTimer?.cancel();
    setState(() {
      _showOtpStep = false;
      _otpError = null;
      _secondsLeft = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _phoneFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isLight = theme.brightness == Brightness.light;
    final accentTextColor = isLight ? cs.tertiary : cs.primary;

    return PopScope(
      canPop: !_isSubmitting,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _showOtpStep ? widget.otpTitle : widget.phoneTitle,
                    style: textTheme.headlineMedium,
                  ),
                ),
                if (_showOtpStep)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Step 2/2',
                      style: textTheme.labelSmall?.copyWith(
                        color: cs.onSecondaryContainer,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _showOtpStep
                  ? 'Code sent to +91 ${_phoneCtrl.text.trim()}'
                  : widget.phoneSubtitle,
              style: textTheme.bodySmall?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 18),
            if (!_showOtpStep) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Text(
                      '+91',
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      focusNode: _phoneFocusNode,
                      autofocus: true,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleSendOtp(),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      onChanged: (_) {
                        setState(() {
                          if (_phoneError != null) _phoneError = null;
                        });
                      },
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: '9876543210',
                        errorText: _phoneError,
                        counterText: '${_phoneCtrl.text.length}/10',
                        prefixIcon: Icon(
                          Iconsax.call_copy,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _isSubmitting ? null : () => _handleSendOtp(),
                child: _isSubmitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: cs.onPrimary,
                        ),
                      )
                    : Text(widget.sendButtonLabel),
              ),
            ] else ...[
              Row(
                children: List.generate(widget.otpLength, (index) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index == widget.otpLength - 1 ? 0 : 8,
                      ),
                      child: SizedBox(
                        height: 52,
                        child: TextField(
                          controller: _otpCtrls[index],
                          focusNode: _otpFocusNodes[index],
                          enabled: !_isSubmitting,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          textInputAction: index == widget.otpLength - 1
                              ? TextInputAction.done
                              : TextInputAction.next,
                          onSubmitted: index == widget.otpLength - 1
                              ? (_) => _handleVerifyOtp()
                              : null,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (value) => _onOtpDigitChanged(index, value),
                          style: GoogleFonts.sourceCodePro(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  BorderSide(color: cs.primary, width: 1.8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: _otpError != null
                                    ? cs.error
                                    : cs.outlineVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              if (_otpError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _otpError!,
                  style: textTheme.bodySmall?.copyWith(color: cs.error),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_secondsLeft > 0)
                    Text(
                      'Resend in $_formattedTimer',
                      style: textTheme.bodySmall,
                    )
                  else
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => _handleSendOtp(isResend: true),
                      style: TextButton.styleFrom(
                        foregroundColor: accentTextColor,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Resend OTP'),
                    ),
                  TextButton(
                    onPressed: _isSubmitting ? null : _changeNumber,
                    style: TextButton.styleFrom(
                      foregroundColor: accentTextColor,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Change number'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _handleVerifyOtp,
                child: _isSubmitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: cs.onPrimary,
                        ),
                      )
                    : Text(widget.verifyButtonLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
