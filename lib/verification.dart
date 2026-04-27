import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'services/auth_service.dart';
import 'utils/widgets.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';


void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: OTPVerificationScreen(),
  ));
}

class OTPVerificationScreen extends StatefulWidget {
  final String? phoneNumber;
  final String? email;
  
  const OTPVerificationScreen({Key? key, this.phoneNumber, this.email}) : super(key: key);

  @override
  _OTPVerificationScreenState createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  String _otpCode = '';
  bool _isLoading = false;

  Future<void> _verifyOTP() async {
    final localizations = AppLocalizations.of(context);
    if (_otpCode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations?.translate('enter_complete_code') ?? 'Please enter complete OTP code')),
      );
      return;
    }

    try {
      setState(() => _isLoading = true);
      
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // For now, simulate verification since backend might not have OTP endpoint
      await Future.delayed(const Duration(seconds: 2));
      
      // Navigate to success or home screen
      Navigator.pushReplacementNamed(context, '/home');
      
    } catch (e) {
      final localizations = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${localizations?.translate('verification_failed') ?? 'Verification failed'}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOTP() async {
    final localizations = AppLocalizations.of(context);
    try {
      setState(() => _isLoading = true);
      
      // Simulate resend OTP
      await Future.delayed(const Duration(seconds: 1));
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations?.translate('otp_sent') ?? 'OTP sent successfully')),
      );
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${localizations?.translate('failed_resend_code') ?? 'Failed to resend OTP'}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
          child: Column(
           // crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  IconButton(
                    icon: Icon(
                      isArabic ? Icons.arrow_forward : Icons.arrow_back,
                      color: theme.iconTheme.color,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  SizedBox(width: 30,),
                  Expanded(
                    child: Center(
                      child: Text(
                        localizations.verification,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 48), // Balance the layout
                ],
              ),

              SizedBox(height: 20),
              Center(
                child: Image.asset(
                  'assets/images/img_2.png',
                  height: 200,
                  width: 200,
                ),
              ),
              SizedBox(height: 50),
              Center(
                child: Text(
                  localizations.translate('enter_otp_below') ?? 'Enter the OTP authentication code below',
                  style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                ),
              ),
              SizedBox(height: 30),
              PinCodeTextField(
                appContext: context,
                length: 4,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(8),
                  fieldHeight: 60,
                  fieldWidth: 60,
                  activeColor: theme.colorScheme.primary,
                  inactiveColor: theme.dividerColor,
                  selectedColor: AppTheme.primaryColor,
                  activeFillColor: theme.cardColor,
                  inactiveFillColor: theme.cardColor,
                  selectedFillColor: theme.cardColor,
                ),
                onChanged: (value) {
                  setState(() {
                    _otpCode = value;
                  });
                },
              ),
              SizedBox(height: 30),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timer_outlined, size: 20, color: theme.iconTheme.color),
                    SizedBox(width: 5),
                    Text(
                      "60s",
                      style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.primaryColorDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextButton(
                  onPressed: _isLoading ? null : _verifyOTP,
                  child: _isLoading
                      ? CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        )
                      : Text(
                          localizations.translate('continue') ?? 'Continue',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
              SizedBox(height: 30),
              Center(
                child: TextButton(
                  onPressed: _isLoading ? null : _resendOTP,
                  child: Text(
                    localizations.translate('resend_code_again') ?? 'Resend the code again',
                    style: TextStyle(color: AppTheme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
