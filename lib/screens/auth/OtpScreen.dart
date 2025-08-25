import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/AuthCubit.dart';
import '../../cubit/auth/AuthState.dart';
import '../../cubit/localiza/locall_cubit.dart';
import '../../locallization/AppLocalizations.dart';
import '../../widgets/OTPInputField.dart';

enum AuthFlow { registration, resetPassword }

class OTPScreen extends StatefulWidget {
  final String phone;
  final AuthFlow flow;
  final String userType; // إضافة userType كمعامل

  const OTPScreen({
    required this.phone,
    required this.flow,
    required this.userType, // إضافة userType
    Key? key,
  }) : super(key: key);

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.userType == 'DR' && !state.carAdded
                        ? 'localizations.authSuccessCarFailed'
                        : 'localizations.authSuccess',
                    style: TextStyle(fontFamily: isArabic ? 'ArabicFont' : 'Poppins'),
                  ),
                  backgroundColor: state.userType == 'DR' && !state.carAdded ? Colors.orange : Colors.green,
                  duration: const Duration(seconds: 5),
                ),
              );
              if (widget.flow == AuthFlow.registration) {
                Navigator.pushReplacementNamed(context, '/main');
              } else if (widget.flow == AuthFlow.resetPassword) {
                Navigator.pushNamed(
                  context,
                  '/reset_password',
                  arguments: {'phone': widget.phone, 'otp': _otpController.text.trim()},
                );
              }
            } else if (state is AuthPendingApproval) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                    style: TextStyle(fontFamily: isArabic ? 'ArabicFont' : 'Poppins'),
                  ),
                  backgroundColor: Colors.blueAccent,
                  duration: const Duration(seconds: 5),
                ),
              );
              // توجيه إلى شاشة الانتظار للسائقين ومقدمي الخدمات
              if (widget.userType == 'DR' || widget.userType == 'PR') {
                Navigator.pushReplacementNamed(context, '/pending_approval');
              }
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.message,
                    style: TextStyle(fontFamily: isArabic ? 'ArabicFont' : 'Poppins'),
                  ),
                  backgroundColor: Colors.redAccent,
                  duration: const Duration(seconds: 5),
                ),
              );
            } else if (state is AuthOTPRequired) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'localizations.otpSent',
                    style: TextStyle(fontFamily: isArabic ? 'ArabicFont' : 'Poppins'),
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is AuthLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF3B82F6),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localizations.verifyOTP,
                        style: TextStyle(
                          fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.language, color: Color(0xFF475569)),
                        onSelected: (lang) {
                          context.read<LocaleCubit>().changeLocale(lang);
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'ar', child: Text('العربية')),
                          const PopupMenuItem(value: 'en', child: Text('English')),
                          const PopupMenuItem(value: 'ku', child: Text('Kurdî')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "${localizations.enterOTP} ${widget.phone}",
                    style: TextStyle(
                      fontSize: 16,
                      color: const Color(0xFF64748B),
                      fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 32),
                  Image.asset(
                    'assets/imgs/otp.png',
                    height: 200,
                  ),
                  const SizedBox(height: 32),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        OTPInputField(
                          controller: _otpController,
                          length: 6,
                          onChanged: (value) {
                            _formKey.currentState?.validate();
                          },
                          validator: (value) {
                            final otp = _otpController.text.trim();
                            if (otp.isEmpty) {
                              return localizations.required;
                            }
                            if (otp.length != 6) {
                              return localizations.invalidOTP;
                            }
                            if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
                              return localizations.invalidOTP;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: state is AuthLoading
                                ? null
                                : () {
                              if (_formKey.currentState!.validate()) {
                                final otp = _otpController.text.trim();
                                context.read<AuthCubit>().verifyOTP(
                                  widget.phone,
                                  otp,
                                  userType: widget.userType, // تمرير userType
                                  flow: widget.flow,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3B82F6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              localizations.verify,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: state is AuthLoading
                              ? null
                              : () {
                            context.read<AuthCubit>().resendOTP(widget.phone);
                          },
                          child: Text(
                            localizations.resendOTP,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3B82F6),
                              fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}