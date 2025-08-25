import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../cubit/auth/AuthCubit.dart';
import '../../cubit/auth/AuthState.dart';
import '../../cubit/localiza/locall_cubit.dart';
import '../../locallization/AppLocalizations.dart';
import '../../setup/app.dart';
import '../../setup/socket_listener_service.dart';
import '../../widgets/CustomTextField.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _phoneError;
  String? _passwordError;
  Country _selectedCountry = Country.parse('EG');

  @override
  void dispose() {
    _phoneNumberController.dispose();
    _passwordController.dispose();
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

  void _handleLoginError(String message) {
    if (message.contains("phone")) {
      _showErrorDialog("رقم الهاتف غير صحيح");
    } else if (message.contains("password")) {
      _showErrorDialog("كلمة المرور خاطئة");
    } else {
      _showErrorDialog("رقم الهاتف او كلمة المرور غير صحيحة");
    }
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
                Navigator.of(context).pop();  // Close the dialog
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
      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFE0E7FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              final token = state.token;
              setupWebSocket(token);
              final userType = state.userType;
              if (userType == 'PR' || userType == 'DR') {
                Navigator.pushReplacementNamed(
                  context,
                  '/provider_driver_main',
                  arguments: {
                    'userType': userType,
                    'serviceType': state.serviceType,
                  },
                );
              } else {
                Navigator.pushReplacementNamed(context, '/main');
                SocketListenerService.init();
              }
            } else if (state is AuthError) {
              _handleLoginError(state.message);
            }
          },
          builder: (context, state) {
            if (state is AuthLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
              );
            }
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          localizations.login,
                          style: TextStyle(
                            fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: PopupMenuButton<String>(
                            color: Colors.white,
                            onSelected: (lang) {
                              context.read<LocaleCubit>().changeLocale(lang);
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(value: 'ar', child: Text('العربية', style: TextStyle(fontFamily: 'Cairo'))),
                              PopupMenuItem(value: 'en', child: Text('English')),
                              PopupMenuItem(value: 'ku', child: Text('Kurdî')),
                            ],
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.language, color: Color(0xFF475569)),
                                Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context).hello,
                      style: TextStyle(
                        fontSize: 16,
                        color: const Color(0xFF64748B),
                        fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 32),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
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
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _passwordController,
                            label: localizations.password,
                            prefixIcon: Icons.lock,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return localizations.required;
                              }
                              if (value!.length < 6) {
                                return localizations.passwordMinLength;
                              }
                              return _passwordError;
                            },
                            errorText: _passwordError,
                            borderRadius: 12,
                            fillColor: Colors.grey[50],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFF160B48), Color(0xFF322C4E)],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _phoneError = null;
                                    _passwordError = null;
                                  });
                                  if (_formKey.currentState!.validate()) {
                                    final fullPhoneNumber = '+${_selectedCountry.phoneCode}${_phoneNumberController.text}';
                                    context.read<AuthCubit>().login(
                                      context
                                      ,fullPhoneNumber,
                                      _passwordController.text,
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  localizations.login,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          TextButton(
                            onPressed: () {

                              Navigator.pushNamed(context, '/forgot_password');
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              AppLocalizations.of(context).forgetPass,
                              style: TextStyle(
                                color: Color(0xFF322C4E),
                                fontSize: 16.sp,
                                fontFamily: 'ArabicFont',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
