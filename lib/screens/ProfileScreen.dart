import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../cubit/profile/profile_cubit.dart';
import '../../cubit/profile/profile_state.dart';
import '../../locallization/AppLocalizations.dart';
import '../../cubit/localiza/locall_cubit.dart';
import '../cubit/auth/AuthCubit.dart';
import '../cubit/auth/AuthState.dart';
import '../models/Profile.dart';
import '../widgets/CustomAppBar.dart';

class ProfileScreen extends StatefulWidget {
  final int? userId;
  const ProfileScreen({Key? key, this.userId}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _hasFetched = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final localizations = AppLocalizations.of(context);
    final authState = context.read<AuthCubit>().state;

    bool isOwnProfile = authState is AuthAuthenticated &&
        (widget.userId == null || widget.userId == authState.userId);

    if (!_hasFetched) {
      context.read<ProfileCubit>().fetchProfile(userId: widget.userId);
      _hasFetched = true;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: CustomAppBar(
        title: localizations.profile,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language, color: Colors.white),
            onSelected: (lang) {
              context.read<LocaleCubit>().changeLocale(lang);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Arabic', child: Text('العربية')),
              const PopupMenuItem(value: 'English', child: Text('English')),
              const PopupMenuItem(value: 'Kurdish', child: Text('Kurdî')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state is ProfileError) {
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
            }
          },
          builder: (context, profileState) {
            return BlocConsumer<AuthCubit, AuthState>(
              listener: (context, authState) {
                if (authState is AuthError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        authState.message,
                        style: TextStyle(fontFamily: isArabic ? 'ArabicFont' : 'Poppins'),
                      ),
                      backgroundColor: Colors.redAccent,
                      duration: const Duration(seconds: 5),
                    ),
                  );
                } else if (authState is AuthInitial) {
                  Navigator.pushNamedAndRemoveUntil(context, '/auth', (route) => false);
                }
              },
              builder: (context, authState) {
                if (profileState is ProfileLoading) {
                  return _buildLoadingState(isArabic);
                } else if (profileState is ProfileLoaded) {
                  return _buildProfileContent(
                    context,
                    profileState.profile,
                    isArabic,
                    localizations,
                    authState,
                    isOwnProfile,
                  );
                } else if (profileState is ProfileError) {
                  return _buildErrorState(context, profileState.message, isArabic, localizations);
                }
                return _buildErrorState(context, localizations.noDataAvailable, isArabic, localizations);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isArabic) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      itemCount: 5,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6))),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message, bool isArabic, AppLocalizations localizations) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => context.read<ProfileCubit>().fetchProfile(userId: widget.userId),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              elevation: 2,
            ),
            child: Text(
              localizations.tryAgain,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent(
      BuildContext context,
      ProfileModel profile,
      bool isArabic,
      AppLocalizations localizations,
      AuthState authState,
      bool isOwnProfile,
      ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF7C4DFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: CircleAvatar(
                radius: 70,
                backgroundColor: Colors.grey[200],
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: profile.image ?? '',
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const CircularProgressIndicator(
                      color: Color(0xFF3B82F6),
                    ),
                    errorWidget: (context, url, error) => Icon(
                      Icons.person_outline,
                      size: 70,
                      color: Colors.grey[600],
                    ),
                    imageBuilder: (context, imageProvider) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: imageProvider,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              profile.name.isNotEmpty ? profile.name : localizations.unknownUser,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              profile.email ?? '',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isOwnProfile && profile.userType == 'provider')
            AnimatedProfileInfoCard(
              title: "الحالة",
              value: profile.onLine ? "متاح" : "غير متاح",
              icon: Icons.wifi,
              isArabic: isArabic,
              delay: 600,
              trailing: Switch(
                value: profile.onLine,
                activeColor: const Color(0xFF3B82F6),
                onChanged: (value) {
                  context.read<ProfileCubit>().updateOnlineStatus(value);
                },
              ),
            ),
          Column(
            children: [
              AnimatedProfileInfoCard(
                title: localizations.fullName,
                value: profile.name,
                icon: Icons.person,
                isArabic: isArabic,
                delay: 100,
              ),
              AnimatedProfileInfoCard(
                title: localizations.phoneNumber,
                value: profile.phone,
                icon: Icons.phone,
                isArabic: isArabic,
                delay: 200,
              ),
              if (profile.email != null && profile.email!.isNotEmpty)
                AnimatedProfileInfoCard(
                  title: localizations.email,
                  value: profile.email!,
                  icon: Icons.email,
                  isArabic: isArabic,
                  delay: 300,
                ),
              if (profile.location != null && profile.location!.isNotEmpty)
                AnimatedProfileInfoCard(
                  title: localizations.selectLocation,
                  value: profile.location!,
                  icon: Icons.location_on,
                  isArabic: isArabic,
                  delay: 400,
                ),
              AnimatedProfileInfoCard(
                title: "في رحلة",
                value: profile.inRide ? "نعم" : "لا",
                icon: Icons.directions_car,
                isArabic: isArabic,
                delay: 500,
              ),
            ],
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
            icon: const Icon(Icons.settings, color: Colors.white),
            label: Text(
              localizations.settings,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: isArabic ? 'ArabicFont' : 'Poppins',
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              elevation: 4,
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedProfileInfoCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool isArabic;
  final int delay;
  final Widget? trailing;

  const AnimatedProfileInfoCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.isArabic,
    required this.delay,
    this.trailing,
  }) : super(key: key);

  @override
  _AnimatedProfileInfoCardState createState() => _AnimatedProfileInfoCardState();
}

class _AnimatedProfileInfoCardState extends State<AnimatedProfileInfoCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.2, 0.8, 0.4, 1.0),
    ));
    Future.delayed(Duration(milliseconds: widget.delay), () => _controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: FadeTransition(
        opacity: _controller,
        child: Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [Colors.white, Colors.grey[50]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.icon, color: const Color(0xFF3B82F6), size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: widget.isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.value.isNotEmpty ? widget.value : 'N/A',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E293B),
                            fontFamily: widget.isArabic ? 'ArabicFont' : 'Poppins',
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  if (widget.trailing != null) ...[
                    const SizedBox(width: 16),
                    widget.trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}