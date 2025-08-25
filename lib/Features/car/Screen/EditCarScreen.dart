import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../widgets/CustomAppBar.dart';
import '../cubit/CarCubit.dart';
import '../models/CarModel.dart';

class EditCarScreen extends StatefulWidget {
  final CarModel car;

  const EditCarScreen({required this.car, super.key});

  @override
  _EditCarScreenState createState() => _EditCarScreenState();
}

class _EditCarScreenState extends State<EditCarScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _colorController;
  late TextEditingController _priceController;
  late TextEditingController _providerNameController;
  File? _selectedImage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _brandController = TextEditingController(text: widget.car.brand);
    _modelController = TextEditingController(text: widget.car.model);
    _colorController = TextEditingController(text: widget.car.color);
    _priceController = TextEditingController(text: widget.car.pricePerHour.toString());
    _providerNameController = TextEditingController(text: widget.car.providerName);
    // If the car has an existing image, it’s assumed to be a file path or URL; handle accordingly
    if (widget.car.image != null && File(widget.car.image!).existsSync()) {
      _selectedImage = File(widget.car.image!);
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    _priceController.dispose();
    _providerNameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });
      try {
        final car = CarModel(
          id: widget.car.id,
          brand: _brandController.text,
          model: _modelController.text,
          color: _colorController.text,
          pricePerHour: double.parse(_priceController.text),
          image: _selectedImage?.path ?? widget.car.image,
          providerName: _providerNameController.text,
          availableSlots: widget.car.availableSlots,
          available: widget.car.available, // أضف هذا
          providerId: widget.car.providerId, // أضف هذا
          providerDetails: widget.car.providerDetails, // أضف هذا
          actualFreeTimes: widget.car.actualFreeTimes, // أضف هذا
          createdAt: widget.car.createdAt, // أضف هذا
        );
        await context.read<CarCubit>().updateCar(widget.car.id, car);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم تحديث السيارة بنجاح',
              style: GoogleFonts.cairo(color: Colors.white),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'فشل في تحديث السيارة: $e',
              style: GoogleFonts.cairo(color: Colors.white),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: CustomAppBar(
        title: 'تعديل السيارة',
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [Colors.white, Colors.grey[50]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(20.0),
                child: ListView(
                  children: [
                    _buildTextFormField(
                      controller: _brandController,
                      label: 'الماركة',
                      validator: (value) =>
                      value!.isEmpty ? 'يرجى إدخال الماركة' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      controller: _modelController,
                      label: 'الموديل',
                      validator: (value) =>
                      value!.isEmpty ? 'يرجى إدخال الموديل' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      controller: _colorController,
                      label: 'اللون',
                      validator: (value) =>
                      value!.isEmpty ? 'يرجى إدخال اللون' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      controller: _priceController,
                      label: 'السعر بالساعة',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value!.isEmpty) return 'يرجى إدخال السعر';
                        if (double.tryParse(value) == null)
                          return 'يرجى إدخال رقم صحيح';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      controller: _providerNameController,
                      label: 'اسم المزود',
                      validator: (value) =>
                      value!.isEmpty ? 'يرجى إدخال اسم المزود' : null,
                    ),
                    const SizedBox(height: 20),
                    _buildImagePicker(),
                    const SizedBox(height: 20),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 300),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.cairo(color: Colors.grey[600]),
          filled: true,
          fillColor: Colors.blueAccent.withOpacity(0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        style: GoogleFonts.cairo(fontSize: 16),
        keyboardType: keyboardType,
        validator: validator,
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'صورة السيارة (اختياري)',
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImage,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.blueAccent.withOpacity(0.1),
              border: Border.all(color: Colors.blueAccent, width: 1),
            ),
            child: _selectedImage == null && widget.car.image == null
                ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo,
                  size: 40,
                  color: Colors.blueAccent,
                ),
                const SizedBox(height: 8),
                Text(
                  'اختر صورة من المعرض',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.blueAccent,
                  ),
                ),
              ],
            )
                : ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _selectedImage != null
                  ? Image.file(
                _selectedImage!,
                fit: BoxFit.cover,
                height: 150,
                width: double.infinity,
              )
                  : Image.network(
                widget.car.image!,
                fit: BoxFit.cover,
                height: 150,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error,
                      size: 40,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'فشل تحميل الصورة',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _isSubmitting ? null : _submit,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isSubmitting ? 0.95 : 1.0),
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF160B48), Color(0xFF322C4E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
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
        child: Center(
          child: _isSubmitting
              ? const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          )
              : Text(
            'حفظ التعديلات',
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}