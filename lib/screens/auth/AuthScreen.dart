import 'package:flutter/material.dart';
import '../../locallization/AppLocalizations.dart';
import 'LoginScreen.dart';
import 'RegisterScreen.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;

  final _formKey = GlobalKey<FormState>();
  String _userType = 'Customer';
  final _fullNameController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  String _preferredLanguage = 'Arabic';
  final _vehicleTypeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleBrandController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _serviceNameController = TextEditingController();
  final _serviceTypeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is bool && args && ModalRoute.of(context)?.isCurrent == true) {
        _showSuccessDialog("تم إرسال رابط التحقق إلى بريدك الإلكتروني. يرجى التحقق منه لتتمكن من التسجيل");
      }
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneNumberController.dispose();
    _passwordController.dispose();
    _vehicleTypeController.dispose();
    _vehicleModelController.dispose();
    _vehicleBrandController.dispose();
    _vehicleColorController.dispose();
    _serviceNameController.dispose();
    _serviceTypeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(

        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF8FAFC), Color(0xFFE0E7FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 105),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                child: _buildTabBar(),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  children: [
                    LoginScreen(),
                    RegisterScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildTabBar() {
    return Container(
      width: 300,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: _currentPage == 0 ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 150,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
              ),
            ),
          ),
          Row(
            children: [
              _buildTabButton(AppLocalizations.of(context).login, 0 , ),
              _buildTabButton(AppLocalizations.of(context).register, 1),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, int pageIndex) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentPage = pageIndex;
            _pageController.animateToPage(pageIndex, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
          });
        },
        child: Container(
          height: 50,
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: _currentPage == pageIndex ? Colors.black87 : Colors.grey,
                fontFamily: 'Cairo',
              fontSize: 17,
            ),
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Colors.white,
            title: Text('نجاح', style: TextStyle(fontFamily: 'NeoSansArabic', fontWeight: FontWeight.w600, color: Color(0xFF160B48))),
            content: Text(message, style: TextStyle(fontFamily: 'NeoSansArabic')),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF160B48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                child: Text('حسنًا', style: TextStyle(fontFamily: 'NeoSansArabic', color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }
}
