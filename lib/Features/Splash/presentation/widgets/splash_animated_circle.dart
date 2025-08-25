import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashAnimatedCircle extends StatefulWidget {
  final VoidCallback onAnimationComplete;

  const SplashAnimatedCircle({super.key, required this.onAnimationComplete});

  @override
  State<SplashAnimatedCircle> createState() => _SplashAnimatedCircleState();
}

class _SplashAnimatedCircleState extends State<SplashAnimatedCircle>
    with TickerProviderStateMixin {
  bool _isInCenter = false;
  bool _isExpanded = false;
  bool _showWelcomeText = false;

  late AnimationController _textController;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _textOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    Timer(const Duration(milliseconds: 100), () {
      if (mounted) {
        _isInCenter = true;
        setState(() {});
      }
    });

    Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        _isExpanded = true;
        setState(() {});
      }

      // Show welcome text after short delay
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) {
          setState(() {
            _showWelcomeText = true;
          });
          _textController.forward();

          // Navigate after animation ends
          Future.delayed(const Duration(seconds: 2), () {
            widget.onAnimationComplete();
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedAlign(
          alignment: _isInCenter ? Alignment.center : Alignment.topCenter,
          curve: Curves.elasticOut,
          duration: const Duration(milliseconds: 2800),
          child:
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            curve: Curves.ease,
            width: _isExpanded ? 2.sh : 20,
            height: _isExpanded ? 2.sh : 20,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF160B48),
                  Color(0xFF322C4E),
                ],
              ),
              borderRadius: BorderRadius.circular(_isExpanded ? 0 : 300),
            ),
          ),
        ),
        if (_showWelcomeText)
          FadeTransition(
            opacity: _textOpacity,
            child: const Text(
              'Welcome',
              style: TextStyle(
                fontSize: 36,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}

