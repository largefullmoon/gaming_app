import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/pages/user/homepage.dart';
import 'package:gaming_app/pages/trader/trader_layout.dart';
import 'services/auth_service.dart';
import 'services/socket_service.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';

class SignInScreen extends StatefulWidget {
  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  // Email/Password login controllers
  final _emailOrPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isPasswordVisible = false;
  
  // OTP signin controllers
  final _phoneController = TextEditingController();
  String _otpCode = '';
  int _otpTimer = 60;
  String? _phoneNumber;
  bool _showOTPInput = false;
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  
  // Common state
  bool _isLoading = false;
  String? _error;
  bool _showOTPSignin = false; // Toggle between email/password and OTP signin

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpControllers.forEach((c) => c.dispose());
    _otpFocusNodes.forEach((f) => f.dispose());
    super.dispose();
  }

  String _validatePhoneNumber(String phone) {
    String cleanPhone = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleanPhone.startsWith('+')) {
      cleanPhone = '+' + cleanPhone.substring(1).replaceAll(RegExp(r'\D'), '');
    } else {
      cleanPhone = cleanPhone.replaceAll(RegExp(r'\D'), '');
    }
    final e164Regex = RegExp(r'^\+?[1-9]\d{7,14}$');
    if (!e164Regex.hasMatch(cleanPhone)) {
      final localizations = AppLocalizations.of(context);
      return localizations?.translate('valid_phone_required') ?? 'Enter a valid international phone number';
    }
    return '';
  }

  String _formatPhoneInput(String value, String previousValue) {
    String cleanValue = value.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleanValue.startsWith('+')) {
      cleanValue = '+' + cleanValue.substring(1).replaceAll(RegExp(r'\D'), '');
    } else {
      cleanValue = cleanValue.replaceAll(RegExp(r'\D'), '');
    }
    if (cleanValue.length > 16) {
      return previousValue;
    }
    return cleanValue;
  }

  Future<void> _sendOTP() async {
    final phoneError = _validatePhoneNumber(_phoneController.text);
    if (phoneError.isNotEmpty) {
      setState(() {
        _error = phoneError;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // Clean phone number
      String cleanPhone = _phoneController.text.replaceAll(RegExp(r'[\s\-()]'), '');
      if (cleanPhone.startsWith('+')) {
        cleanPhone = '+' + cleanPhone.substring(1).replaceAll(RegExp(r'\D'), '');
      } else {
        cleanPhone = cleanPhone.replaceAll(RegExp(r'\D'), '');
      }

      // Check if user exists
      final userExists = await authService.checkUserByPhone(cleanPhone);
      if (!userExists) {
        final localizations = AppLocalizations.of(context);
        setState(() {
          _error = localizations?.translate('no_account_found') ?? 'No account found with this phone number. Please sign up first.';
          _isLoading = false;
        });
        return;
      }

      // Send OTP for signin
      final otpResponse = await authService.sendOTP(cleanPhone, purpose: 'signin');
      
      if (otpResponse.success) {
        setState(() {
          _phoneNumber = cleanPhone;
          _showOTPInput = true;
          _otpTimer = 60;
          _isLoading = false;
        });
        _startOTPTimer();
      } else {
        setState(() {
          _error = otpResponse.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      final localizations = AppLocalizations.of(context);
      setState(() {
        _error = '${localizations?.translate('failed_send_code') ?? 'Failed to send verification code'}: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  void _startOTPTimer() {
    _otpTimer = 60;
    Future.doWhile(() async {
      await Future.delayed(Duration(seconds: 1));
      if (mounted && _otpTimer > 0) {
        setState(() {
          _otpTimer--;
        });
        return _otpTimer > 0;
      }
      return false;
    });
  }

  void _handleOTPInput(int index, String value) {
    if (value.length <= 1 && RegExp(r'^[0-9]*$').hasMatch(value)) {
      _otpControllers[index].text = value;
      if (value.isNotEmpty && index < 5) {
        _otpFocusNodes[index + 1].requestFocus();
      }
      setState(() {
        _otpCode = _otpControllers.map((c) => c.text).join('');
        _error = null;
      });
    }
  }

  Future<void> _verifyOTP() async {
    final localizations = AppLocalizations.of(context);
    if (_otpCode.length != 6) {
      setState(() {
        _error = localizations?.translate('enter_complete_code') ?? 'Please enter the complete 6-digit code';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final socketService = Provider.of<SocketService>(context, listen: false);
      
      await authService.signinWithOTP(_phoneNumber!, _otpCode);

      // Connect to socket after successful login
      socketService.handleAuthChange();

      if (mounted) {
        final user = authService.currentUser;
        if (user != null && user.isTrader) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => TraderLayout(initialRoute: '/trader/dashboard'),
            ),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        }
      }
    } catch (e) {
      final localizations = AppLocalizations.of(context);
      setState(() {
        _error = localizations?.translate('invalid_verification_code') ?? 'Invalid verification code. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _resendOTP() async {
    if (_otpTimer > 0) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final otpResponse = await authService.sendOTP(_phoneNumber!, purpose: 'signin');
      
      if (otpResponse.success) {
        setState(() {
          _otpTimer = 60;
          _otpCode = '';
          _otpControllers.forEach((c) => c.clear());
          _isLoading = false;
        });
        _otpFocusNodes[0].requestFocus();
        _startOTPTimer();
      } else {
        setState(() {
          _error = otpResponse.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      final localizations = AppLocalizations.of(context);
      setState(() {
        _error = '${localizations?.translate('failed_resend_code') ?? 'Failed to resend code'}: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  String _formatPhoneNumber(String phone) {
    if (phone.length == 10) {
      return '(${phone.substring(0, 3)}) ${phone.substring(3, 6)}-${phone.substring(6)}';
    }
    return phone;
  }

  Future<void> _handleEmailPasswordLogin() async {
    final localizations = AppLocalizations.of(context);
    if (_emailOrPhoneController.text.trim().isEmpty) {
      setState(() {
        _error = localizations?.translate('email_or_phone_required') ?? 'Email or phone number is required';
      });
      return;
    }

    if (_passwordController.text.isEmpty) {
      setState(() {
        _error = localizations?.translate('password_required') ?? 'Password is required';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final socketService = Provider.of<SocketService>(context, listen: false);
      
      await authService.login(
        _emailOrPhoneController.text.trim(),
        _passwordController.text,
      );

      // Connect to socket after successful login
      socketService.handleAuthChange();

      if (mounted) {
        final user = authService.currentUser;
        if (user != null && user.isTrader) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => TraderLayout(initialRoute: '/trader/dashboard'),
            ),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        }
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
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
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                  children: [
                    IconButton(
                      icon: Icon(
                        isArabic ? Icons.arrow_forward : Icons.arrow_back,
                        color: theme.iconTheme.color,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: Center(
                        child: Image.asset(
                          'assets/images/img_1.png',
                          height: 150,
                          width: 150,
                        ),
                      ),
                    ),
                    SizedBox(width: 48), // Balance for symmetry
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  localizations.signIn,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                SizedBox(height: 20),
                if (_showOTPSignin)
                  _showOTPInput ? _buildOTPInput() : _buildPhoneInput()
                else
                  _buildEmailPasswordLogin(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailPasswordLogin() {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _emailOrPhoneController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: localizations.translate('email_or_phone'),
            hintText: localizations.translate('enter_email_or_phone'),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: Icon(Icons.email_outlined),
          ),
          onChanged: (value) {
            setState(() {
              _error = null;
            });
          },
        ),
        SizedBox(height: 16),
        TextField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            labelText: localizations.password,
            hintText: localizations.translate('enter_password'),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
          ),
          onChanged: (value) {
            setState(() {
              _error = null;
            });
          },
        ),
        SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Checkbox(
                  value: _rememberMe,
                  onChanged: (value) {
                    setState(() {
                      _rememberMe = value ?? false;
                    });
                  },
                ),
                Text(
                  localizations.rememberMe,
                  style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                // Navigate to forgot password page
                Navigator.of(context).pushNamed('/recover-password');
              },
              child: Text(
                localizations.forgotPassword,
                style: TextStyle(color: AppTheme.primaryColor),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              border: Border.all(color: theme.colorScheme.error),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.onErrorContainer, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        SizedBox(height: 24),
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
            onPressed: _isLoading ? null : _handleEmailPasswordLogin,
            child: _isLoading
                ? CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                : Text(
                    localizations.signIn,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
          ),
        ),
        SizedBox(height: 24),
        // Divider with "or"
        Row(
          children: [
            Expanded(child: Divider(color: theme.dividerColor)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                localizations.translate('or') ?? 'or',
                style: TextStyle(color: theme.textTheme.bodyMedium?.color),
              ),
            ),
            Expanded(child: Divider(color: theme.dividerColor)),
          ],
        ),
        SizedBox(height: 24),
        // OTP Signin Button
        Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.primaryColor, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                _showOTPSignin = true;
                _error = null;
              });
            },
            icon: Icon(Icons.phone, color: AppTheme.primaryColor),
            label: Text(
              localizations.translate('switch_to_otp'),
              style: TextStyle(color: AppTheme.primaryColor, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneInput() {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.phone, size: 64, color: AppTheme.primaryColor),
        SizedBox(height: 16),
        Text(
          localizations.translate('switch_to_otp'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: theme.textTheme.titleLarge?.color,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8),
        Text(
          localizations.translate('enter_phone') ?? 'Enter your phone number to receive a verification code',
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        ),
        SizedBox(height: 24),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: localizations.translate('phone_number'),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onChanged: (value) {
            final formatted = _formatPhoneInput(value, _phoneController.text);
            if (formatted != value) {
              _phoneController.value = TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            }
            setState(() {
              _error = null;
            });
          },
        ),
        if (_error != null) ...[
          SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
          ),
        ],
        SizedBox(height: 24),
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
            onPressed: _isLoading ? null : _sendOTP,
            child: _isLoading
                ? CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                : Text(
                    localizations.translate('send_verification_code') ?? 'Send Verification Code',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
          ),
        ),
        SizedBox(height: 16),
        TextButton(
          onPressed: () {
            setState(() {
              _showOTPSignin = false;
              _showOTPInput = false;
              _phoneController.clear();
              _error = null;
            });
          },
          child: Text(
            localizations.translate('back_to_login_options') ?? '← Back to Login Options',
            style: TextStyle(color: theme.textTheme.bodyMedium?.color),
          ),
        ),
      ],
    );
  }

  Widget _buildOTPInput() {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.lock_outline, size: 64, color: AppTheme.primaryColor),
        SizedBox(height: 16),
        Text(
          localizations.translate('enter_verification_code'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: theme.textTheme.titleLarge?.color,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8),
        Text(
          localizations.translate('we_sent_code_to'),
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        ),
        SizedBox(height: 4),
        Text(
          _formatPhoneNumber(_phoneNumber!),
          style: TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, (index) {
            return Container(
              width: 48,
              height: 56,
              margin: EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: _otpControllers[index],
                focusNode: _otpFocusNodes[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (value) => _handleOTPInput(index, value),
                onTap: () {
                  _otpControllers[index].selection = TextSelection.collapsed(
                    offset: _otpControllers[index].text.length,
                  );
                },
              ),
            );
          }),
        ),
        if (_error != null) ...[
          SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
        SizedBox(height: 16),
        Text(
          _otpTimer > 0
              ? "${localizations.translate('didnt_receive_code')} ${localizations.translate('resend_in')} ${_otpTimer}${localizations.translate('seconds')}"
              : localizations.translate('didnt_receive_code') ?? "Didn't receive the code?",
          style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 12),
          textAlign: TextAlign.center,
        ),
        if (_otpTimer == 0)
          TextButton(
            onPressed: _isLoading ? null : _resendOTP,
            child: Text(
              localizations.translate('resend_code'),
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
        SizedBox(height: 24),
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
            onPressed: (_isLoading || _otpCode.length != 6) ? null : _verifyOTP,
            child: _isLoading
                ? CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                : Text(
                    localizations.signIn,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
          ),
        ),
        SizedBox(height: 16),
        TextButton(
          onPressed: () {
            setState(() {
              _showOTPInput = false;
              _phoneNumber = null;
              _otpCode = '';
              _otpControllers.forEach((c) => c.clear());
            });
          },
          child: Text(
            isArabic ? '${localizations.translate('use_different_phone')} ←' : '← ${localizations.translate('use_different_phone')}',
            style: TextStyle(color: theme.textTheme.bodyMedium?.color),
          ),
        ),
        SizedBox(height: 8),
        TextButton(
          onPressed: () {
            setState(() {
              _showOTPSignin = false;
              _showOTPInput = false;
              _phoneController.clear();
              _phoneNumber = null;
              _otpCode = '';
              _otpControllers.forEach((c) => c.clear());
              _error = null;
            });
          },
          child: Text(
            '← Back to Login Options',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }
}
