import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Common scaffold wrapper that adds drawer and menu button to all screens
class CommonScaffold extends StatelessWidget {
  final Widget body;
  final String title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showBackButton;
  final bool showLogoInTitle;

  const CommonScaffold({
    super.key,
    required this.body,
    required this.title,
    this.actions,
    this.floatingActionButton,
    this.showBackButton = false,
    this.showLogoInTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final glass = GlassTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: glass.scaffoldGradient,
          stops: glass.scaffoldGradientStops,
        ),
      ),
      child: Stack(
        children: [
          // Animated / Blurred Background Orbs for Glassmorphism
          Positioned(
            top: -screenSize.height * 0.1,
            right: -screenSize.width * 0.1,
            child: Container(
              width: screenSize.width * 0.6,
              height: screenSize.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: glass.orbBlue,
              ),
            ),
          ),
          Positioned(
            top: screenSize.height * 0.3,
            left: -screenSize.width * 0.2,
            child: Container(
              width: screenSize.width * 0.45,
              height: screenSize.width * 0.45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: glass.orbOrange,
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 40.0, sigmaY: 40.0),
              child: Container(
                color: glass.backdropOverlay,
              ),
            ),
          ),
          // Transparent Scaffold 
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: glass.appBarColor,
              elevation: 0,
              scrolledUnderElevation: 0,
              iconTheme: IconThemeData(color: glass.textPrimary),
              flexibleSpace: ClipRRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: Colors.transparent),
                ),
              ),
              leading: showBackButton
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      onPressed: () => Navigator.pop(context),
                    )
                  : Builder(
                      builder: (context) => IconButton(
                        icon: PremiumMenuIcon(),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
              title: showLogoInTitle
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: glass.logoContainerColor,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                               BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.1), blurRadius: 5),
                            ]
                          ),
                          child: const Image(
                            image: AssetImage('assets/logo/logo.png'),
                            width: 24,
                            height: 24,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          title,
                          style: AppTextStyles.heading3.copyWith(color: glass.textPrimary, fontWeight: FontWeight.bold)
                        ),
                      ],
                    )
                  : Text(
                      title,
                      style: AppTextStyles.heading3.copyWith(color: glass.textPrimary, fontWeight: FontWeight.bold)
                    ),
              actions: actions,
            ),
            drawer: const AppDrawer(),
            body: body,
            bottomNavigationBar: const PremiumBottomBar(),
            floatingActionButton: floatingActionButton,
          ),
        ],
      ),
    );
  }
}
