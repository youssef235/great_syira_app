import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/localiza/locall_cubit.dart';
import '../locallization/AppLocalizations.dart';
import '../widgets/CustomAppBar.dart';

class WalletScreen extends StatefulWidget {
  @override
  _WalletScreenState createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double _balance = 50.0; // Mock balance
  final _amountController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: CustomAppBar(
        title: localizations.wallet,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.notifications_none, color: Colors.white, size: 28),
          //   onPressed: () {
          //     ScaffoldMessenger.of(context).showSnackBar(
          //       SnackBar(content: Text(localizations.needHelp)),
          //     );
          //   },
          // ),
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
              localizations.wallet,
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
              localizations.manageFundsSubtitle,
              style: TextStyle(
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: isArabic ? TextAlign.end : TextAlign.start,
            ),
            const SizedBox(height: 24),
            AnimatedBalanceCard(
              balance: _balance,
              currency: localizations.currency,
              isArabic: isArabic,
            ),
            const SizedBox(height: 24),
            AnimatedInputCard(
              controller: _amountController,
              errorText: _errorText,
              isArabic: isArabic,
              onAddFunds: () {
                final amountText = _amountController.text;
                if (amountText.isEmpty) {
                  setState(() => _errorText = localizations.required);
                  return;
                }
                final amount = double.tryParse(amountText);
                if (amount == null || amount <= 0) {
                  setState(() => _errorText = isArabic ? 'أدخل مبلغًا صالحًا' : 'Enter a valid amount');
                  return;
                }
                setState(() {
                  _balance += amount;
                  _amountController.clear();
                  _errorText = null;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.balanceUpdated)),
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
}

class AnimatedBalanceCard extends StatefulWidget {
  final double balance;
  final String currency;
  final bool isArabic;

  const AnimatedBalanceCard({
    Key? key,
    required this.balance,
    required this.currency,
    required this.isArabic,
  }) : super(key: key);

  @override
  _AnimatedBalanceCardState createState() => _AnimatedBalanceCardState();
}

class _AnimatedBalanceCardState extends State<AnimatedBalanceCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedBalanceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.balance != widget.balance) {
      _controller.reset();
      _controller.forward();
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
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF3B82F6), const Color(0xFF7C4DFF)],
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
        child: Column(
          crossAxisAlignment: widget.isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              localizations.currentBalance,
              style: TextStyle(
                fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.9),
              ),
              textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.balance.toStringAsFixed(2)} ${widget.currency}',
              style: TextStyle(
                fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedInputCard extends StatefulWidget {
  final TextEditingController controller;
  final String? errorText;
  final bool isArabic;
  final VoidCallback onAddFunds;

  const AnimatedInputCard({
    Key? key,
    required this.controller,
    required this.errorText,
    required this.isArabic,
    required this.onAddFunds,
  }) : super(key: key);

  @override
  _AnimatedInputCardState createState() => _AnimatedInputCardState();
}

class _AnimatedInputCardState extends State<AnimatedInputCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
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
    return SlideTransition(
      position: _offsetAnimation,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            TextField(
              controller: widget.controller,
              decoration: InputDecoration(
                labelText: localizations.amountToAdd,
                errorText: widget.errorText,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                ),
                labelStyle: TextStyle(
                  fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                  color: Colors.grey[600],
                ),
                prefixIcon: Icon(Icons.attach_money, color: Colors.grey[600]),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              keyboardType: TextInputType.number,
              textAlign: widget.isArabic ? TextAlign.end : TextAlign.start,
              textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: widget.onAddFunds,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                localizations.addFunds,
                style: TextStyle(
                  fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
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
                      localizations.manageFunds,
                      style: TextStyle(
                        fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations.manageFundsSubtitle,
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