import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/localiza/locall_cubit.dart';
import '../locallization/AppLocalizations.dart';
import '../widgets/CustomAppBar.dart';

class OrderHistoryScreen extends StatelessWidget {
  // Mock data for orders
  final List<Map<String, dynamic>> orders = [
    {
      'id': '1',
      'service': 'requestCar',
      'date': '2025-05-01',
      'status': 'completed',
      'amount': '15.00',
    },
    {
      'id': '2',
      'service': 'foodDelivery',
      'date': '2025-04-30',
      'status': 'cancelled',
      'amount': '10.00',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: CustomAppBar(
        title: localizations.history,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language, color: Colors.white, size: 28),
            onSelected: (lang) {
              context.read<LocaleCubit>().changeLocale(lang);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'Arabic',
                child: Text(
                  'العربية',
                  style: TextStyle(fontFamily: isArabic ? 'ArabicFont' : 'Poppins', fontSize: 16),
                ),
              ),
              PopupMenuItem(
                value: 'English',
                child: Text(
                  'English',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 16),
                ),
              ),
              PopupMenuItem(
                value: 'Kurdish',
                child: Text(
                  'Kurdî',
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 16),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              localizations.history,
              style: TextStyle(
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
              textAlign: isArabic ? TextAlign.end : TextAlign.start,
            ),
            const SizedBox(height: 8),
            Text(
              localizations.manageOrdersSubtitle,
              style: TextStyle(
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: isArabic ? TextAlign.end : TextAlign.start,
            ),
            const SizedBox(height: 24),
            orders.isEmpty
                ? _buildEmptyState(context, isArabic, localizations)
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return AnimatedOrderCard(
                  order: orders[index],
                  isArabic: isArabic,
                  index: index,
                );
              },
            ),
            const SizedBox(height: 24),
            AnimatedPromoCard(isArabic: isArabic),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isArabic, AppLocalizations localizations) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history, color: Colors.grey, size: 80),
          const SizedBox(height: 16),
          Text(
            isArabic ? 'لا توجد طلبات سابقة' : 'No previous orders',
            style: TextStyle(
              fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(localizations.selectService)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(
              localizations.selectService,
              style: TextStyle(
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getServiceLabel(BuildContext context, String service) {
    final localizations = AppLocalizations.of(context);
    switch (service) {
      case 'requestCar':
        return localizations.requestCar;
      case 'foodDelivery':
        return localizations.foodDelivery;
      case 'carRental':
        return localizations.carRental;
      case 'maintenance':
        return localizations.maintenance;
      case 'delivery':
        return localizations.delivery;
      case 'store':
        return localizations.store;
      default:
        return service;
    }
  }

  String _getStatusLabel(BuildContext context, String status) {
    final localizations = AppLocalizations.of(context);
    switch (status) {
      case 'completed':
        return localizations.completed;
      case 'cancelled':
        return localizations.cancelled;
      default:
        return status;
    }
  }
}

class AnimatedOrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final bool isArabic;
  final int index;

  const AnimatedOrderCard({
    Key? key,
    required this.order,
    required this.isArabic,
    required this.index,
  }) : super(key: key);

  @override
  _AnimatedOrderCardState createState() => _AnimatedOrderCardState();
}

class _AnimatedOrderCardState extends State<AnimatedOrderCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.index * 100), () => _controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final order = widget.order;
    final isCompleted = order['status'] == 'completed';

    return SlideTransition(
      position: _offsetAnimation,
      child: GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizations.serviceDetails)),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCompleted ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? Icons.check_circle : Icons.cancel,
                  color: isCompleted ? Colors.green : Colors.red,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: widget.isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${OrderHistoryScreen()._getServiceLabel(context, order['service'])} (#${order['id']})',
                      style: TextStyle(
                        fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E293B),
                      ),
                      textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${localizations.date}: ${order['date']}',
                      style: TextStyle(
                        fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
                    ),
                    Text(
                      '${localizations.status}: ${OrderHistoryScreen()._getStatusLabel(context, order['status'])}',
                      style: TextStyle(
                        fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
                    ),
                    Text(
                      '${localizations.amount}: ${order['amount']} ${localizations.currency}',
                      style: TextStyle(
                        fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimatedPromoCard extends StatefulWidget {
  final bool isArabic;

  const AnimatedPromoCard({Key? key, required this.isArabic}) : super(key: key);

  @override
  _AnimatedPromoCardState createState() => _AnimatedPromoCardState();
}

class _AnimatedPromoCardState extends State<AnimatedPromoCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return FadeTransition(
      opacity: _fadeAnimation,
      child: GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizations.contactSupport)),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF0288D1), const Color(0xFF4FC3F7)],
              begin: widget.isArabic ? Alignment.topRight : Alignment.topLeft,
              end: widget.isArabic ? Alignment.bottomLeft : Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: widget.isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.manageOrders,
                      style: TextStyle(
                        fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations.manageOrdersSubtitle,
                      style: TextStyle(
                        fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.isArabic ? Icons.arrow_back : Icons.arrow_forward,
                  color: const Color(0xFF0288D1),
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}