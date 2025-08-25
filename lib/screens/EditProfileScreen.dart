import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../cubit/profile/profile_cubit.dart';
import '../../cubit/profile/profile_state.dart';
import '../widgets/CustomAppBar.dart';
import '../widgets/CustomTextField.dart';
import 'dart:io';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _locationController;
  bool _isLoadingLocation = false;
  String? _locationError;
  String? _profileImageUrl;
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _locationController = TextEditingController();

    final cubit = context.read<ProfileCubit>();
    if (cubit.state is! ProfileLoaded) {
      cubit.fetchProfile();
    } else {
      _initializeControllers(cubit.state as ProfileLoaded);
    }
  }

  void _initializeControllers(ProfileLoaded state) {
    final profile = state.profile;
    _nameController.text = profile.name;
    _emailController.text = profile.email ?? '';
    _locationController.text = profile.location ?? '';
    _profileImageUrl = profile.image;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    if (!mounted) return;
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _locationError = 'تم رفض إذن الموقع');
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Store coordinates
      _latitude = position.latitude;
      _longitude = position.longitude;

      String? locationName = await getPlaceNameFromLatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _locationController.text = locationName ?? 'موقع غير معروف';
      });

      if (locationName != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم تحديد الموقع: $locationName')),
        );
      }
    } catch (e) {
      setState(() => _locationError = 'فشل في الحصول على الموقع');
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  Future<String?> getPlaceNameFromLatLng(double latitude, double longitude) async {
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
          return 'موقع غير معروف';
        }

        return addressParts.join('، ');
      }
    } catch (e) {
      print("خطأ أثناء جلب اسم المكان: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في جلب اسم الموقع: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
    return 'موقع غير معروف';
  }

  Future<File?> _compressImage(File file) async {
    try {
      final filePath = file.absolute.path;
      final lastIndex = filePath.lastIndexOf('.');
      final outPath = "${filePath.substring(0, lastIndex)}_compressed.jpg";
      var result = await FlutterImageCompress.compressAndGetFile(
        filePath,
        outPath,
        quality: 70,
        minWidth: 512,
        minHeight: 512,
      );
      if (result != null) {
        print('Image compressed successfully: ${result.path}');
        return File(result.path);
      } else {
        print('Compression failed, using original file: ${file.path}');
        return file;
      }
    } catch (e) {
      print('Error compressing image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فشل في ضغط الصورة، سيتم استخدام الملف الأصلي')),
      );
      return file;
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        final bytes = await image.readAsBytes();

        setState(() {
          _selectedImage = image;
          _imageBytes = Uint8List.fromList(bytes);
          _profileImageUrl = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في تحميل الصورة: ${e.toString()}')),
        );
      }
    }
  }

  Future<bool> _requestStoragePermission() async {
    PermissionStatus status;
    if (Platform.isAndroid) {
      if (await Permission.storage.isGranted) {
        return true;
      }
      status = await Permission.storage.request();
      if (!status.isGranted) {
        status = await Permission.photos.request();
      }
    } else if (Platform.isIOS) {
      status = await Permission.photos.request();
    } else {
      return false;
    }

    if (status.isGranted) {
      return true;
    } else if (status.isPermanentlyDenied) {
      await openAppSettings();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تفعيل إذن المعرض من الإعدادات')),
      );
      return false;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: CustomAppBar(title: "تعديل البيانات الشخصية"),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileError && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is ProfileUpdated && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم تحديث البيانات بنجاح')),
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/profile',
                  (route) => false,
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading || state is ProfileInitial || state is ProfileUpdating) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProfileLoaded) {
            _initializeControllers(state);
          } else if (state is ProfileUpdated) {
            _initializeControllers(ProfileLoaded(profile: state.profile));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickProfileImage,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.grey[300],
                              ),
                              child: _buildProfileImage(),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Color(0xFF6200EA),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      CustomTextField(
                        controller: _nameController,
                        label: 'الاسم الكامل',
                        prefixIcon: Icons.person,
                        validator: (value) => value!.isEmpty ? 'الاسم مطلوب' : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _emailController,
                        label: 'البريد الإلكتروني',
                        prefixIcon: Icons.email,
                        validator: (value) {
                          if (value!.isNotEmpty &&
                              !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                  .hasMatch(value)) {
                            return 'البريد الإلكتروني غير صالح';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _locationController,
                        label: 'الموقع',
                        prefixIcon: Icons.location_on,
                        suffixIcon: _isLoadingLocation
                            ? const CircularProgressIndicator(strokeWidth: 2)
                            : IconButton(
                          icon: const Icon(Icons.my_location),
                          onPressed: _pickLocation,
                        ),
                        validator: (value) => _locationError ??
                            (value!.isEmpty ? 'الموقع مطلوب' : null),
                      ),
                      const SizedBox(height: 24),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6200EA), Color(0xFFBB86FC)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: state is ProfileUpdating
                              ? null
                              : () async {
                            if (_formKey.currentState!.validate()) {
                              bool? confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('تأكيد التغييرات'),
                                  content: const Text('هل أنت متأكد من حفظ التغييرات؟'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('إلغاء'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('حفظ'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                File? imageToSave = _selectedImage != null ? File(_selectedImage!.path) : null;
                                if (imageToSave != null) {
                                  print('Image to send: ${imageToSave.path}');
                                  if (!await imageToSave.exists()) {
                                    print('Image file does not exist: ${imageToSave.path}');
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('الصورة المختارة غير موجودة')),
                                    );
                                    return;
                                  }
                                } else {
                                  print('No image selected');
                                }

                                Map<String, dynamic> dataToSend = {
                                  'name': _nameController.text.trim(),
                                  if (_emailController.text.isNotEmpty) 'email': _emailController.text.trim(),
                                  if (_latitude != null && _longitude != null) 'location': '${_latitude},${_longitude}',
                                };

                                print('Data to send: $dataToSend, Image: ${imageToSave?.path ?? "none"}');

                                if (mounted) {
                                  context.read<ProfileCubit>().updateProfile(
                                    data: dataToSend,
                                    imageFile: imageToSave,
                                  );
                                }
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: state is ProfileUpdating
                              ? const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          )
                              : const Text(
                            'حفظ التغييرات',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileImage() {
    if (_imageBytes != null) {
      return ClipOval(
        child: Image.memory(
          Uint8List.fromList(_imageBytes!),
          fit: BoxFit.cover,
          width: 120,
          height: 120,
          errorBuilder: (context, error, stackTrace) {
            print('Error loading memory image: $error');
            return _buildAvatarIcon();
          },
        ),
      );
    }

    if (_selectedImage != null) {
      return ClipOval(
        child: Image.file(
          File(_selectedImage!.path),
          fit: BoxFit.cover,
          width: 120,
          height: 120,
          errorBuilder: (context, error, stackTrace) {
            print('Error loading file image: $error');
            return _buildAvatarIcon();
          },
        ),
      );
    }

    if (_profileImageUrl?.isNotEmpty ?? false) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: _profileImageUrl!,
          fit: BoxFit.cover,
          width: 120,
          height: 120,
          placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
          errorWidget: (context, url, error) {
            print('Error loading network image: $error, URL: $url');
            return _buildAvatarIcon();
          },
        ),
      );
    }

    return _buildAvatarIcon();
  }

  Widget _buildAvatarIcon() {
    return Center(
      child: Icon(
        Icons.person,
        size: 50,
        color: Colors.grey[600],
      ),
    );
  }
}