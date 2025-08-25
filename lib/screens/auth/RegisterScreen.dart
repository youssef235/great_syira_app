import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:country_picker/country_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../../api_services/ApiClient.dart';
import '../../api_services/ApiService_request.dart';
import '../../cubit/auth/AuthCubit.dart';
import '../../cubit/auth/AuthState.dart';
import '../../cubit/localiza/locall_cubit.dart';
import '../../cubit/localiza/locall_state.dart';
import '../../locallization/AppLocalizations.dart';
import '../../widgets/CustomDropdown.dart';
import 'package:geocoding/geocoding.dart';
import '../PendingApprovalScreen.dart';
import 'OtpScreen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> _availableServices = [];
  int? _selectedServiceId;
  bool _isLoadingServices = true;
  String? _userType;
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _carMakeController = TextEditingController();
  final _carModelController = TextEditingController();
  final _carYearController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _carColorController = TextEditingController();
  String? _imagePath;
  String? _idDocumentPath;
  String? _noCriminalRecordPath;
  String? _driverLicensePath;
  String? _carFrontImagePath;
  String? _carBackImagePath;
  String? _carSideImagePath;
  String? _carDocumentPath;
  Country _selectedCountry = Country.parse('EG');
  double? _latitude;
  double? _longitude;
  String? _locationName;
  String? _imageError;
  String? _idDocumentError;
  String? _noCriminalRecordError;
  String? _driverLicenseError;
  String? _carFrontImageError;
  String? _carBackImageError;
  String? _carSideImageError;
  String? _carDocumentError;
  String? _locationError;
  bool _isPickingImage = false;
  bool _isPickingIdDocument = false;
  bool _isPickingNoCriminalRecord = false;
  bool _isPickingDriverLicense = false;
  bool _isPickingCarFrontImage = false;
  bool _isPickingCarBackImage = false;
  bool _isPickingCarSideImage = false;
  bool _isPickingCarDocument = false;
  bool _isPickingLocation = false;
  List<Map<String, dynamic>> _carTypes = [];
  int? _selectedCarTypeId;
  bool _isLoadingCarTypes = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadServices();
      _loadCarTypes();
    });
  }

  Future<void> _loadCarTypes() async {
    final localizations = AppLocalizations.of(context);
    try {
      final response = await ApiService(ApiClient(baseUrl: 'https://ridenew-production-d802.up.railway.app/')).getCarTypes();
      if (mounted) {
        setState(() {
          _carTypes = List<Map<String, dynamic>>.from(response);
          _isLoadingCarTypes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingCarTypes = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.failedToLoadCarTypes.replaceFirst('%s', e.toString())),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _loadServices() async {
    final localizations = AppLocalizations.of(context);
    try {
      final services = await ApiService(ApiClient(baseUrl: 'https://ridenew-production-d802.up.railway.app/')).getServices();
      if (mounted) {
        setState(() {
          _availableServices = services;
          _isLoadingServices = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingServices = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.failedToLoadServices.replaceFirst('%s', e.toString())),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _carMakeController.dispose();
    _carModelController.dispose();
    _carYearController.dispose();
    _licensePlateController.dispose();
    _carColorController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(String type) async {
    final localizations = AppLocalizations.of(context);
    setState(() {
      if (type == 'image') _isPickingImage = true;
      else if (type == 'id_document') _isPickingIdDocument = true;
      else if (type == 'no_criminal_record') _isPickingNoCriminalRecord = true;
      else if (type == 'driver_license') _isPickingDriverLicense = true;
      else if (type == 'car_front_image') _isPickingCarFrontImage = true;
      else if (type == 'car_back_image') _isPickingCarBackImage = true;
      else if (type == 'car_side_image') _isPickingCarSideImage = true;
      else if (type == 'car_document') _isPickingCarDocument = true;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          if (type == 'image') {
            _imagePath = result.files.single.path;
            _imageError = null;
          } else if (type == 'id_document') {
            _idDocumentPath = result.files.single.path;
            _idDocumentError = null;
          } else if (type == 'no_criminal_record') {
            _noCriminalRecordPath = result.files.single.path;
            _noCriminalRecordError = null;
          } else if (type == 'driver_license') {
            _driverLicensePath = result.files.single.path;
            _driverLicenseError = null;
          } else if (type == 'car_front_image') {
            _carFrontImagePath = result.files.single.path;
            _carFrontImageError = null;
          } else if (type == 'car_back_image') {
            _carBackImagePath = result.files.single.path;
            _carBackImageError = null;
          } else if (type == 'car_side_image') {
            _carSideImagePath = result.files.single.path;
            _carSideImageError = null;
          } else if (type == 'car_document') {
            _carDocumentPath = result.files.single.path;
            _carDocumentError = null;
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.failedToPickFile.replaceFirst('%s', e.toString())),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      setState(() {
        if (type == 'image') _isPickingImage = false;
        else if (type == 'id_document') _isPickingIdDocument = false;
        else if (type == 'no_criminal_record') _isPickingNoCriminalRecord = false;
        else if (type == 'driver_license') _isPickingDriverLicense = false;
        else if (type == 'car_front_image') _isPickingCarFrontImage = false;
        else if (type == 'car_back_image') _isPickingCarBackImage = false;
        else if (type == 'car_side_image') _isPickingCarSideImage = false;
        else if (type == 'car_document') _isPickingCarDocument = false;
      });
    }
  }

  Future<String?> getPlaceNameFromLatLng(double latitude, double longitude) async {
    final localizations = AppLocalizations.of(context);
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        String street = place.street?.trim() ?? '';
        String locality = place.locality?.trim() ?? place.subAdministrativeArea?.trim() ?? '';
        String country = place.country?.trim() ?? '';

        street = street.replaceAll(RegExp(r'[0-9]'), '').trim();
        street = street.replaceAll(RegExp(r'[^\u0600-\u06FF\s]'), '').trim();

        List<String> addressParts = [];
        if (street.isNotEmpty) addressParts.add(street);
        if (locality.isNotEmpty) addressParts.add(locality);
        if (country.isNotEmpty) addressParts.add(country);

        if (addressParts.isEmpty) {
          return localizations.unknownLocation;
        }

        return addressParts.join('، ');
      }
    } catch (e) {
      print("${localizations.failedToGetPlaceName.replaceFirst('%s', e.toString())}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.failedToGetPlaceName.replaceFirst('%s', e.toString())),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
    return localizations.unknownLocation;
  }

  Future<void> _pickLocation() async {
    final localizations = AppLocalizations.of(context);
    setState(() {
      _isPickingLocation = true;
    });
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizations.locationPermissionDenied)),
          );
          return;
        }
      }
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      String? locationName = await getPlaceNameFromLatLng(position.latitude, position.longitude);

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationName = locationName;
        _locationError = null;
      });

      if (locationName != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.locationSelectedMessage.replaceFirst('%s', locationName))),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.failedToGetLocation.replaceFirst('%s', e.toString()))),
      );
    } finally {
      setState(() {
        _isPickingLocation = false;
      });
    }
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

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF3B82F6),
        ),
      ),
    );
  }

  void _showErrorDialog(List<String> errors) {
    final localizations = AppLocalizations.of(context);
    if (errors.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 24),
            const SizedBox(width: 8),
            Text(
              localizations.requiredFields,
              style: GoogleFonts.rubik(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...errors.map((error) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
                  Expanded(
                    child: Text(
                      error,
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 8),
            Text(
              localizations.fillRequiredFields,
              style: GoogleFonts.rubik(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              localizations.ok,
              style: GoogleFonts.rubik(
                color: const Color(0xFF3B82F6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return BlocConsumer<LocaleCubit, LocaleState>(
      listener: (context, state) {
        if (state is LocaleError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF8FAFC), Color(0xFFE0E7FF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child:
              BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state is AuthLoading) {
                    _showLoadingDialog();
                  } else {
                    Navigator.of(context, rootNavigator: true).pop();
                    if (state is AuthOTPRequired) {
                      // توجيه جميع المستخدمين إلى شاشة التحقق من الـ OTP
                      Navigator.pushNamed(
                        context,
                        '/verify-otp',
                        arguments: {
                          'phone': state.phone,
                          'userType': _userType == 'Driver' ? 'DR' : _userType == 'Customer' ? 'CU' : 'PR',
                          'flow': AuthFlow.registration,
                        },
                      );
                    } else if (state is AuthPendingApproval) {
                      if (_userType == 'Driver' || _userType == 'ServiceProvider') {
                        Navigator.pushReplacementNamed(context, '/pending_approval');
                      }
                    } else if (state is AuthError) {
                      if (state.message.contains(localizations.accountPending) || state.message.contains("approval")) {
                        if (_userType == 'Driver' || _userType == 'ServiceProvider') {
                          Navigator.pushReplacementNamed(context, '/pending_approval');
                        } else {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(localizations.accountCreated),
                              content: Text(state.message),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(localizations.ok),
                                ),
                              ],
                            ),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.message),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    }
                  }
                },
                builder: (context, state) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              localizations.register,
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
                                itemBuilder: (context) => [
                                  PopupMenuItem(value: 'ar', child: Text(localizations.languageArabic, style: TextStyle(fontFamily: 'Cairo'))),
                                  PopupMenuItem(value: 'en', child: Text(localizations.languageEnglish)),
                                  PopupMenuItem(value: 'ku', child: Text(localizations.languageKurdish)),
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
                          localizations.start,
                          style: GoogleFonts.rubik(
                            fontSize: 16,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFF8FAFC), Color(0xFFE0E7FF)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                ProfilePicturePicker(
                                  imagePath: _imagePath,
                                  onTap: () => _pickFile('image'),
                                  isArabic: isArabic,
                                  uploadText: localizations.uploadImage,
                                  errorText: _imageError,
                                  isLoading: _isPickingImage,
                                ),
                                const SizedBox(height: 16),
                                CustomDropdownFormField<String>(
                                  value: _userType,
                                  onChanged: (value) {
                                    setState(() {
                                      _userType = value;
                                      _selectedServiceId = null;
                                    });
                                  },
                                  label: localizations.userType,
                                  prefixIcon: Icons.person,
                                  validator: (value) {
                                    if (value == null) {
                                      return localizations.selectUserType;
                                    }
                                    return null;
                                  },
                                  items: ['Customer', 'Driver', 'ServiceProvider'].map((type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(
                                      type == 'Customer'
                                          ? localizations.customer
                                          : type == 'Driver'
                                          ? localizations.driver
                                          : localizations.sp,
                                    ),
                                  )).toList(),
                                ),
                                const SizedBox(height: 16),
                                if (_userType == 'ServiceProvider' && !_isLoadingServices)
                                  CustomDropdownFormField<int>(
                                    value: _selectedServiceId,
                                    onChanged: (value) => setState(() => _selectedServiceId = value),
                                    label: localizations.serviceType,
                                    prefixIcon: Icons.work,
                                    validator: (value) {
                                      if (value == null) {
                                        return localizations.selectServiceType;
                                      }
                                      return null;
                                    },
                                    items: _availableServices.map((service) {
                                      return DropdownMenuItem<int>(
                                        value: service['id'],
                                        child: Text(service['name']),
                                      );
                                    }).toList(),
                                  ),
                                if (_userType == 'ServiceProvider' && _isLoadingServices)
                                  const Center(child: CircularProgressIndicator(color: Color(0xFF322C4E))),
                                if (_userType == 'ServiceProvider' && !_isLoadingServices && _availableServices.isEmpty)
                                  Text(
                                    localizations.noServicesAvailable,
                                    style: GoogleFonts.rubik(color: Colors.redAccent),
                                  ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _fullNameController,
                                  label: localizations.fullName,
                                  prefixIcon: Icons.person,
                                  validator: (value) {
                                    if (value?.trim().isEmpty ?? true) {
                                      return localizations.enterFullName;
                                    }
                                    if (value!.trim().length < 2) {
                                      return localizations.invalidNameFormat;
                                    }
                                    return null;
                                  },
                                  borderRadius: 12,
                                  fillColor: Colors.grey[50],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: _showCountryPicker,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.grey.shade300),
                                          borderRadius: BorderRadius.circular(12),
                                          color: Colors.grey[50],
                                        ),
                                        child: Text(
                                          '+${_selectedCountry.phoneCode}',
                                          style: GoogleFonts.rubik(fontSize: 16),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: CustomTextField(
                                        controller: _phoneController,
                                        label: localizations.phoneNumber,
                                        prefixIcon: Icons.phone,
                                        padding: EdgeInsets.zero,
                                        keyboardType: TextInputType.phone,
                                        validator: (value) {
                                          if (value?.trim().isEmpty ?? true) {
                                            return localizations.enterPhoneNumber;
                                          }
                                          if (!RegExp(r'^\d{8,12}$').hasMatch(value!.trim())) {
                                            return localizations.invalidPhoneFormat;
                                          }
                                          return null;
                                        },
                                        borderRadius: 12,
                                        fillColor: Colors.grey[50],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _emailController,
                                  label: localizations.emailOptional,
                                  prefixIcon: Icons.email,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value?.trim().isNotEmpty ?? false) {
                                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!.trim())) {
                                        return localizations.invalidEmailFormat;
                                      }
                                    }
                                    return null;
                                  },
                                  borderRadius: 12,
                                  fillColor: Colors.grey[50],
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _passwordController,
                                  label: localizations.password,
                                  prefixIcon: Icons.lock,
                                  obscureText: true,
                                  validator: (value) {
                                    if (value?.trim().isEmpty ?? true) {
                                      return localizations.enterPassword;
                                    }
                                    if (value!.trim().length < 6) {
                                      return localizations.passwordMinLength;
                                    }
                                    return null;
                                  },
                                  borderRadius: 12,
                                  fillColor: Colors.grey[50],
                                ),
                                if (_userType != null && _userType != 'Customer' && _userType != 'Driver') ...[
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _idDocumentPath == null ? localizations.idDocument : localizations.idDocumentSelected,
                                    icon: Icons.badge,
                                    onTap: () => _pickFile('id_document'),
                                    filePath: _idDocumentPath,
                                    isArabic: isArabic,
                                    errorText: _idDocumentError,
                                    isLoading: _isPickingIdDocument,
                                    borderRadius: 12.0, // Optional, matches CustomTextField
                                    fillColor: Colors.grey[50], // Optional, matches CustomTextField
                                  ),
                                ],
                                if (_userType == 'Driver') ...[
                                  const SizedBox(height: 16),
                                  CustomDropdownFormField<int>(
                                    value: _selectedCarTypeId,
                                    onChanged: (value) => setState(() => _selectedCarTypeId = value),
                                    label: localizations.selectCarType,
                                    prefixIcon: Icons.directions_car,
                                    validator: (value) {
                                      if (value == null) {
                                        return localizations.selectCarTypeError;
                                      }
                                      return null;
                                    },
                                    items: _carTypes.map((car) {
                                      return DropdownMenuItem<int>(
                                        value: car['id'],
                                        child: Text(car['name']),
                                      );
                                    }).toList(),
                                  ),
                                  if (_isLoadingCarTypes)
                                    const Center(child: CircularProgressIndicator(color: Color(0xFF322C4E))),
                                  if (!_isLoadingCarTypes && _carTypes.isEmpty)
                                    Text(
                                      localizations.noCarTypesAvailable,
                                      style: GoogleFonts.rubik(color: Colors.redAccent),
                                    ),
                                  const SizedBox(height: 16),
                                  CustomTextField(
                                    controller: _carMakeController,
                                    label: localizations.carMake,
                                    prefixIcon: Icons.directions_car,
                                    validator: (value) {
                                      if (value?.trim().isEmpty ?? true) {
                                        return localizations.enterCarMake;
                                      }
                                      return null;
                                    },
                                    borderRadius: 12,
                                    fillColor: Colors.grey[50],
                                  ),
                                  const SizedBox(height: 16),
                                  CustomTextField(
                                    controller: _carModelController,
                                    label: localizations.carModel,
                                    prefixIcon: Icons.directions_car,
                                    validator: (value) {
                                      if (value?.trim().isEmpty ?? true) {
                                        return localizations.enterCarModel;
                                      }
                                      return null;
                                    },
                                    borderRadius: 12,
                                    fillColor: Colors.grey[50],
                                  ),
                                  const SizedBox(height: 16),
                                  CustomTextField(
                                    controller: _carYearController,
                                    label: localizations.carYear,
                                    prefixIcon: Icons.calendar_today,
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value?.trim().isEmpty ?? true) {
                                        return localizations.enterCarYear;
                                      }
                                      final year = int.tryParse(value!.trim());
                                      if (year == null || year < 1900 || year > DateTime.now().year) {
                                        return localizations.invalidCarYear;
                                      }
                                      return null;
                                    },
                                    borderRadius: 12,
                                    fillColor: Colors.grey[50],
                                  ),
                                  const SizedBox(height: 16),
                                  CustomTextField(
                                    controller: _licensePlateController,
                                    label: localizations.licensePlate,
                                    prefixIcon: Icons.confirmation_number,
                                    validator: (value) {
                                      if (value?.trim().isEmpty ?? true) {
                                        return localizations.enterLicensePlate;
                                      }
                                      return null;
                                    },
                                    borderRadius: 12,
                                    fillColor: Colors.grey[50],
                                  ),
                                  const SizedBox(height: 16),
                                  CustomTextField(
                                    controller: _carColorController,
                                    label: localizations.carColor,
                                    prefixIcon: Icons.color_lens,
                                    validator: (value) {
                                      if (value?.trim().isEmpty ?? true) {
                                        return localizations.enterCarColor;
                                      }
                                      return null;
                                    },
                                    borderRadius: 12,
                                    fillColor: Colors.grey[50],
                                  ),
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _idDocumentPath == null ? localizations.idDocument : localizations.idDocumentSelected,
                                    icon: Icons.badge,
                                    onTap: () => _pickFile('id_document'),
                                    filePath: _idDocumentPath,
                                    isArabic: isArabic,
                                    errorText: _idDocumentError,
                                    isLoading: _isPickingIdDocument,
                                  ),
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _noCriminalRecordPath == null ? localizations.noCriminalRecord : localizations.noCriminalRecordSelected,
                                    icon: Icons.verified,
                                    onTap: () => _pickFile('no_criminal_record'),
                                    filePath: _noCriminalRecordPath,
                                    isArabic: isArabic,
                                    errorText: _noCriminalRecordError,
                                    isLoading: _isPickingNoCriminalRecord,
                                  ),
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _driverLicensePath == null ? localizations.driverLicense : localizations.driverLicenseSelected,
                                    icon: Icons.drive_eta,
                                    onTap: () => _pickFile('driver_license'),
                                    filePath: _driverLicensePath,
                                    isArabic: isArabic,
                                    errorText: _driverLicenseError,
                                    isLoading: _isPickingDriverLicense,
                                  ),
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _carDocumentPath == null ? localizations.uploadCarDocument : localizations.carDocumentSelected,
                                    icon: Icons.description,
                                    onTap: () => _pickFile('car_document'),
                                    filePath: _carDocumentPath,
                                    isArabic: isArabic,
                                    errorText: _carDocumentError,
                                    isLoading: _isPickingCarDocument,
                                  ),
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _carFrontImagePath == null ? localizations.carFrontImage : localizations.carFrontImageSelected,
                                    icon: Icons.camera_alt,
                                    onTap: () => _pickFile('car_front_image'),
                                    filePath: _carFrontImagePath,
                                    isArabic: isArabic,
                                    errorText: _carFrontImageError,
                                    isLoading: _isPickingCarFrontImage,
                                  ),
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _carBackImagePath == null ? localizations.carBackImage : localizations.carBackImageSelected,
                                    icon: Icons.camera_alt,
                                    onTap: () => _pickFile('car_back_image'),
                                    filePath: _carBackImagePath,
                                    isArabic: isArabic,
                                    errorText: _carBackImageError,
                                    isLoading: _isPickingCarBackImage,
                                  ),
                                  const SizedBox(height: 16),
                                  ModernFilePicker(
                                    label: _carSideImagePath == null ? localizations.carSideImage : localizations.carSideImageSelected,
                                    icon: Icons.camera_alt,
                                    onTap: () => _pickFile('car_side_image'),
                                    filePath: _carSideImagePath,
                                    isArabic: isArabic,
                                    errorText: _carSideImageError,
                                    isLoading: _isPickingCarSideImage,
                                  ),
                                ],
                                const SizedBox(height: 16),
                                ModernFilePicker(
                                  label: _latitude == null ? localizations.selectLocation : (_locationName ?? localizations.locationSelected),
                                  icon: Icons.location_on,
                                  onTap: _pickLocation,
                                  filePath: _latitude != null ? '$_latitude,$_longitude' : null,
                                  isArabic: isArabic,
                                  errorText: _locationError,
                                  isLoading: _isPickingLocation,
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [Color(0xFF160B48), Color(0xFF322C4E)],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  width: double.infinity,
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: state is AuthLoading
                                        ? null
                                        : () {
                                      final localizations = AppLocalizations.of(context);
                                      List<String> errors = [];

                                      if (!_formKey.currentState!.validate()) {
                                        if (_userType == null) {
                                          errors.add(localizations.selectUserType);
                                        }
                                        if (_fullNameController.text.trim().isEmpty) {
                                          errors.add(localizations.enterFullName);
                                        }
                                        if (_phoneController.text.trim().isEmpty) {
                                          errors.add(localizations.enterPhoneNumber);
                                        }
                                        if (_passwordController.text.trim().isEmpty) {
                                          errors.add(localizations.enterPassword);
                                        }
                                        if (_userType == 'ServiceProvider' && _selectedServiceId == null) {
                                          errors.add(localizations.selectServiceType);
                                        }
                                        if (_userType == 'Driver' && _selectedCarTypeId == null) {
                                          errors.add(localizations.selectCarTypeError);
                                        }
                                        if (_userType == 'Driver' && _carMakeController.text.trim().isEmpty) {
                                          errors.add(localizations.enterCarMake);
                                        }
                                        if (_userType == 'Driver' && _carModelController.text.trim().isEmpty) {
                                          errors.add(localizations.enterCarModel);
                                        }
                                        if (_userType == 'Driver' && _carYearController.text.trim().isEmpty) {
                                          errors.add(localizations.enterCarYear);
                                        }
                                        if (_userType == 'Driver' && _licensePlateController.text.trim().isEmpty) {
                                          errors.add(localizations.enterLicensePlate);
                                        }
                                        if (_userType == 'Driver' && _carColorController.text.trim().isEmpty) {
                                          errors.add(localizations.enterCarColor);
                                        }
                                      }

                                      if (_imagePath == null) {
                                        errors.add(localizations.uploadProfileImage);
                                      }
                                      if (_userType != 'Customer') {
                                        if (_idDocumentPath == null) {
                                          errors.add(localizations.uploadIdDocument);
                                        }
                                        if (_userType == 'Driver') {
                                          if (_noCriminalRecordPath == null) {
                                            errors.add(localizations.uploadNoCriminalRecord);
                                          }
                                          if (_driverLicensePath == null) {
                                            errors.add(localizations.uploadDriverLicense);
                                          }
                                          if (_carDocumentPath == null) {
                                            errors.add(localizations.uploadCarDocument);
                                          }
                                          if (_carFrontImagePath == null) {
                                            errors.add(localizations.uploadCarFrontImage);
                                          }
                                          if (_carBackImagePath == null) {
                                            errors.add(localizations.uploadCarBackImage);
                                          }
                                          if (_carSideImagePath == null) {
                                            errors.add(localizations.uploadCarSideImage);
                                          }
                                        }
                                      }
                                      if (_latitude == null) {
                                        errors.add(localizations.selectLocationError);
                                      }

                                      if (errors.isNotEmpty) {
                                        _showErrorDialog(errors);
                                        return;
                                      }

                                      final isDriver = _userType == 'Driver';
                                      final userTypeCode = isDriver ? 'PR' : _userType == 'Customer' ? 'CU' : 'PR';
                                      final fullPhoneNumber = '+${_selectedCountry.phoneCode}${_phoneController.text.trim()}';

                                      final additionalData = isDriver
                                          ? {
                                        'driver_profile': {
                                          'license': _licensePlateController.text.trim(),
                                        },
                                        'car': {
                                          'type': _carMakeController.text.trim(),
                                          'model': _carModelController.text.trim(),
                                          'number': _licensePlateController.text.trim(),
                                          'color': _carColorController.text.trim(),
                                          'uploaded_images': [
                                            if (_carFrontImagePath != null) _carFrontImagePath,
                                            if (_carBackImagePath != null) _carBackImagePath,
                                            if (_carSideImagePath != null) _carSideImagePath,
                                            if (_idDocumentPath != null) _idDocumentPath,
                                            if (_noCriminalRecordPath != null) _noCriminalRecordPath,
                                            if (_driverLicensePath != null) _driverLicensePath,
                                            if (_carDocumentPath != null) _carDocumentPath,
                                          ],
                                        },
                                        if (_selectedCarTypeId != null) 'name_of_car_id': _selectedCarTypeId,
                                      }
                                          : _userType == 'Customer'
                                          ? null
                                          : {
                                        'driver_profile': {
                                          'documents': [
                                            if (_idDocumentPath != null) _idDocumentPath,
                                          ],
                                        },
                                      };

                                      final location = _latitude != null && _longitude != null ? '$_latitude,$_longitude' : null;

                                      context.read<AuthCubit>().register(
                                        fullName: _fullNameController.text.trim(),
                                        phone: fullPhoneNumber,
                                        password: _passwordController.text.trim(),
                                        userType: userTypeCode,
                                        serviceId: isDriver ? '5' : _selectedServiceId?.toString(),
                                        email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
                                        imagePath: _imagePath,
                                        documentsPath: null,
                                        additionalData: additionalData,
                                        location: location,
                                      );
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
                                      localizations.register,
                                      style: GoogleFonts.rubik(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class ProfilePicturePicker extends StatefulWidget {
  final String? imagePath;
  final VoidCallback onTap;
  final bool isArabic;
  final String uploadText;
  final String? errorText;
  final bool isLoading;

  const ProfilePicturePicker({
    super.key,
    this.imagePath,
    required this.onTap,
    required this.isArabic,
    required this.uploadText,
    this.errorText,
    required this.isLoading,
  });

  @override
  _ProfilePicturePickerState createState() => _ProfilePicturePickerState();
}

class _ProfilePicturePickerState extends State<ProfilePicturePicker> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    if (widget.errorText != null) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant ProfilePicturePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != null && oldWidget.errorText == null) {
      _controller.forward();
    } else if (widget.errorText == null && oldWidget.errorText != null) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              onTap: widget.isLoading ? null : widget.onTap,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[200],
                      border: Border.all(
                        color: widget.errorText != null
                            ? Colors.redAccent
                            : _isHovered && !widget.isLoading
                            ? const Color(0xFF3B82F6)
                            : Colors.grey.shade300,
                        width: widget.errorText != null ? 3 : _isHovered && !widget.isLoading ? 3 : 2,
                      ),
                      boxShadow: _isHovered && !widget.isLoading
                          ? [
                        BoxShadow(
                          color: const Color(0xFF3B82F6).withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                          : [],
                    ),
                    child: widget.isLoading
                        ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                    )
                        : widget.imagePath == null
                        ? const Icon(
                      Icons.add_a_photo_outlined,
                      size: 35,
                      color: Color(0xFF64748B),
                    )
                        : ClipOval(
                      child: Image.file(
                        File(widget.imagePath!),
                        fit: BoxFit.cover,
                        width: 120,
                        height: 120,
                      ),
                    ),
                  ),
                  if (_isHovered && !widget.isLoading)
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.4),
                      ),
                      child: Center(
                        child: Text(
                          widget.uploadText,
                          style: GoogleFonts.rubik(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        FadeTransition(
          opacity: _fadeAnimation,
          child: widget.errorText != null
              ? Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              widget.errorText!,
              style: GoogleFonts.rubik(
                color: Colors.redAccent,
                fontSize: 12,
              ),
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class ModernFilePicker extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? filePath;
  final bool isArabic;
  final String? errorText;
  final bool isLoading;
  final double borderRadius;
  final Color? fillColor;

  const ModernFilePicker({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.filePath,
    required this.isArabic,
    this.errorText,
    required this.isLoading,
    this.borderRadius = 12.0,
    this.fillColor,
  });

  @override
  _ModernFilePickerState createState() => _ModernFilePickerState();
}

class _ModernFilePickerState extends State<ModernFilePicker>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    if (widget.errorText != null) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant ModernFilePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != null && oldWidget.errorText == null) {
      _controller.forward();
    } else if (widget.errorText == null && oldWidget.errorText != null) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final textDirection = widget.isArabic ? TextDirection.ltr : TextDirection.rtl;

    return Column(
      crossAxisAlignment:
      widget.isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Directionality(
          textDirection: textDirection, // استخدام textDirection بناءً على اللغة
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              onTap: widget.isLoading ? null : widget.onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: widget.fillColor ??
                      (_isHovered && !widget.isLoading
                          ? const Color(0xFFF8FAFC)
                          : Colors.grey[50]),
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  border: Border.all(
                    color: widget.errorText != null
                        ? Colors.redAccent
                        : _isHovered && !widget.isLoading
                        ? const Color(0xFF322C4E)
                        : Colors.grey.shade300,
                    width: widget.errorText != null
                        ? 2
                        : _isHovered && !widget.isLoading
                        ? 2
                        : 1,
                  ),
                  boxShadow: _isHovered && !widget.isLoading
                      ? [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                      : [],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  // تغيير ترتيب العناصر بناءً على اللغة
                  mainAxisAlignment: widget.isArabic ? MainAxisAlignment.end : MainAxisAlignment.start,
                  children: widget.isArabic
                      ? _buildArabicLayout(localizations)
                      : _buildEnglishLayout(localizations),
                ),
              ),
            ),
          ),
        ),
        FadeTransition(
          opacity: _fadeAnimation,
          child: widget.errorText != null
              ? Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              widget.errorText!,
              style: GoogleFonts.rubik(
                color: Colors.redAccent,
                fontSize: 12,
              ),
              textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // بناء التخطيط للغة العربية (الرموز على اليمين)
  List<Widget> _buildArabicLayout(AppLocalizations localizations) {
    return [
      if (_isHovered && !widget.isLoading)
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            localizations.dragOrUpload,
            style: GoogleFonts.rubik(
              color: const Color(0xFF3B82F6),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              widget.label,
              style: GoogleFonts.rubik(
                color: const Color(0xFF475569),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
            if (widget.filePath != null && !widget.isLoading)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        widget.filePath!.split('/').last,
                        style: GoogleFonts.rubik(
                          color: const Color(0xFF64748B),
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      widget.isLoading
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
          strokeWidth: 2,
        ),
      )
          : Icon(
        widget.icon,
        color: const Color(0xFF322C4E),
        size: 24,
      ),
    ];
  }

  // بناء التخطيط للغة الإنجليزية (الرموز على اليسار)
  List<Widget> _buildEnglishLayout(AppLocalizations localizations) {
    return [
      widget.isLoading
          ? const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
          strokeWidth: 2,
        ),
      )
          : Icon(
        widget.icon,
        color: const Color(0xFF322C4E),
        size: 24,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: GoogleFonts.rubik(
                color: const Color(0xFF475569),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (widget.filePath != null && !widget.isLoading)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.filePath!.split('/').last,
                        style: GoogleFonts.rubik(
                          color: const Color(0xFF64748B),
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      if (_isHovered && !widget.isLoading)
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            localizations.dragOrUpload,
            style: GoogleFonts.rubik(
              color: const Color(0xFF3B82F6),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
    ];
  }
}
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final TextInputType? keyboardType;
  final double borderRadius;
  final Color? fillColor;
  final EdgeInsetsGeometry? padding;
  final String? errorText;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.keyboardType,
    required this.borderRadius,
    this.fillColor,
    this.padding,
    this.errorText,
  });

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    if (widget.errorText != null) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != null && oldWidget.errorText == null) {
      _controller.forward();
    } else if (widget.errorText == null && oldWidget.errorText != null) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: widget.padding ?? const EdgeInsets.only(bottom: 8.0),
          child: TextFormField(
            controller: widget.controller,
            obscureText: widget.obscureText,
            validator: widget.validator,
            keyboardType: widget.keyboardType,
            textAlign: isArabic ? TextAlign.end : TextAlign.start,
            style: GoogleFonts.rubik(
              fontSize: 16,
              color: const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              labelText: widget.label,
              labelStyle: GoogleFonts.rubik(
                color: const Color(0xFF64748B),
                fontSize: 14,
              ),
              floatingLabelStyle: GoogleFonts.rubik(
                color: const Color(0xFF322C4E),
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(widget.prefixIcon, color: const Color(0xFF322C4E))
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? IconButton(
                icon: Icon(widget.suffixIcon, color: Colors.grey),
                onPressed: widget.onSuffixIconPressed,
              )
                  : null,
              filled: true,
              fillColor: widget.fillColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: const BorderSide(
                  color: Color(0xFF322C4E),
                  width: 2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
        FadeTransition(
          opacity: _fadeAnimation,
          child: widget.errorText != null
              ? Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              widget.errorText!,
              style: GoogleFonts.rubik(
                color: Colors.redAccent,
                fontSize: 12,
              ),
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}