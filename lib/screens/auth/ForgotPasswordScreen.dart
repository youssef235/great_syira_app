import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:country_picker/country_picker.dart';
import '../../cubit/auth/AuthCubit.dart';
import '../../cubit/auth/AuthState.dart';
import '../../locallization/AppLocalizations.dart';
import '../../widgets/CustomTextField.dart';
import 'OtpScreen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneNumberController = TextEditingController();
  String? _phoneError;
  Country _selectedCountry = Country.parse('EG');

  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  void _showCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      onSelect: (Country country) {
        setState(() {
          _selectedCountry = country;
        });
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text('خطأ', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text(message, style: TextStyle(fontSize: 16)),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('حسناً', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('إعادة تعيين كلمة المرور'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthOTPRequired) {
            Navigator.pushNamed(
              context,
              '/verify-otp',
              arguments: {
                'phone': state.phone,
                'flow': AuthFlow.resetPassword, // Explicitly pass resetPassword flow
              },
            );
          } else if (state is AuthError) {
            _showErrorDialog(state.message);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    'أدخل رقم الهاتف الخاص بحسابك',
                    style: TextStyle(
                      fontSize: 16,
                      color: const Color(0xFF64748B),
                      fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      InkWell(
                        onTap: _showCountryPicker,
                        child: Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            border: Border.all(color: _phoneError != null ? Colors.redAccent : Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.phone, size: 20, color: Color(0xFF322C4E)),
                              const SizedBox(width: 6),
                              Text(
                                '+${_selectedCountry.phoneCode}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                                ),
                              ),
                              Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CustomTextField(
                          controller: _phoneNumberController,
                          label: localizations.phoneNumber,
                          keyboardType: TextInputType.phone,
                          padding: EdgeInsets.zero,
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return localizations.required;
                            }
                            if (!RegExp(r'^\d{8,12}$').hasMatch(value!)) {
                              return localizations.invalidPhoneFormat;
                            }
                            return _phoneError;
                          },
                          errorText: _phoneError,
                          borderRadius: 12,
                          fillColor: Colors.grey[50],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _phoneError = null;
                        });
                        if (_formKey.currentState!.validate()) {
                          final fullPhoneNumber = '+${_selectedCountry.phoneCode}${_phoneNumberController.text}';
                          context.read<AuthCubit>().sendOTP(fullPhoneNumber);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'أرسل الرمز',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}