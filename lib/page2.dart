import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/signin.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';
import 'services/language_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<RegisterScreen> {
  int selectedIndex = 0; // 0 for Register, 1 for SignIn

  void onButtonPressed(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/images/img_1.png',
              height: 336,
              width: 284,
            ),
            SizedBox(height: 20),

            // Merged Buttons Container
            Container(
              margin: EdgeInsets.symmetric(horizontal: 70),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: AppTheme.secondaryColor),
              ),
              child: Row(
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  // Register Button
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        onButtonPressed(0);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedIndex == 0
                            ? null
                            : theme.cardColor,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            topRight: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomRight: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        height: 50,
                        decoration: selectedIndex == 0
                            ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.primaryColorDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            topRight: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomRight: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        )
                            : null,
                        child: Text(
                          localizations.register,
                          style: TextStyle(
                            color: selectedIndex == 0 ? Colors.white : AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // SignIn Button
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        onButtonPressed(1);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedIndex == 1
                            ? null
                            : theme.cardColor,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                            topLeft: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomLeft: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        height: 50,
                        decoration: selectedIndex == 1
                            ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.primaryColorDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                            topLeft: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomLeft: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        )
                            : null,
                        child: Text(
                          localizations.signIn,
                          style: TextStyle(
                            color: selectedIndex == 1 ? Colors.white : AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 50),

            // Next button
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.primaryColorDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: TextButton(
                onPressed: () {
                  if(selectedIndex==0){
                    Navigator.of(context).pushNamed('/signup');
                  }
                  else{
                    Navigator.of(context).pushNamed('/signin');
                  }
                },
                style: TextButton.styleFrom(
                  shape: CircleBorder(),
                  backgroundColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                ),
                child: Icon(
                  isArabic ? Icons.arrow_back : Icons.arrow_forward,
                  color: Colors.white,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}