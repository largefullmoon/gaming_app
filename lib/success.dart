import 'package:flutter/material.dart';
import 'package:gaming_app/IconNavBar.dart';
import 'package:gaming_app/pages/user/homepage.dart';
import 'dart:math' as math;
import 'package:gaming_app/pages/user/myorder.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Success Page',
      home: SuccessPage(),
    );
  }
}

class SuccessPage extends StatefulWidget {
  @override
  _SuccessPageState createState() => _SuccessPageState();
}

class _SuccessPageState extends State<SuccessPage>
    with TickerProviderStateMixin {
  late AnimationController _floatingController;
  late AnimationController _confettiController;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    // Floating animation for the astronaut
    _floatingController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    );

    _floatingAnimation = Tween<double>(
      begin: -10.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));

    // Confetti animation
    _confettiController = AnimationController(
      duration: Duration(seconds: 4),
      vsync: this,
    );

    // Start animations
    _floatingController.repeat(reverse: true);
    _confettiController.repeat();
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Confetti background
            _buildConfettiBackground(),

            // Main content
            Column(
              children: [
                // Close button

                // Spacer to center content
                Expanded(
                  flex: 2,
                  child: SizedBox(),
                ),

                // Animated astronaut illustration
                AnimatedBuilder(
                  animation: _floatingAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatingAnimation.value),
                      child: Container(
                        width: 280,
                        height: 280,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset(
                              'assets/images/confirm.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: theme.cardColor,
                                  child: Icon(
                                    Icons.image,
                                    color: theme.iconTheme.color,
                                    size: 30,
                                  ),
                                );
                              },
                            ),

                          ],
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 60),

                // Success text
                Text(
                  localizations.success,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),

                SizedBox(height: 16),

                // Description text
                Text(
                  localizations.translate('order_will_be_delivered_soon') ?? 'Your order will be delivered soon.',
                  style: TextStyle(
                    fontSize: 16,
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  localizations.thankYou,
                  style: TextStyle(
                    fontSize: 16,
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),

                // Spacer
                Expanded(
                  flex: 1,
                  child: SizedBox(),
                ),

                // Buttons
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      // See my order button
                      Container(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed('/order');
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: theme.dividerColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            localizations.translate('see_my_order') ?? 'See my order',
                            style: TextStyle(
                              color: theme.textTheme.bodyLarge?.color,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16),

                      // Go to Home page button
                      Container(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed('/home');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            localizations.translate('go_to_home') ?? 'Go to Home page',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 40),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfettiBackground() {
    return AnimatedBuilder(
      animation: _confettiController,
      builder: (context, child) {
        return Stack(
          children: List.generate(20, (index) {
            final random = math.Random(index);
            final xPosition = random.nextDouble() * MediaQuery.of(context).size.width;
            final animationOffset = (_confettiController.value + random.nextDouble()) % 1.0;
            final yPosition = -50 + (MediaQuery.of(context).size.height + 100) * animationOffset;

            return Positioned(
              left: xPosition,
              top: yPosition,
              child: Transform.rotate(
                angle: animationOffset * 6.28 + random.nextDouble() * 6.28,
                child: Container(
                  width: random.nextInt(8) + 4,
                  height: random.nextInt(20) + 10,
                  decoration: BoxDecoration(
                    color: [
                      Colors.orange,
                      Colors.blue,
                      Colors.red,
                      Colors.yellow,
                      Colors.green,
                      Colors.purple,
                    ][random.nextInt(6)],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}