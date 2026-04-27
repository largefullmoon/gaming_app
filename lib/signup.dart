import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/socket_service.dart';
import 'pages/user/homepage.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';

void main() => runApp(SignUpApp());

class SignUpApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sign Up UI',
      theme: ThemeData(fontFamily: 'Roboto'),
      home: SignUpScreen(),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  /// Optional initial role: 'user' or 'trader'. Used when opening as "Join as trader" or "Join as user".
  final String? initialRole;

  const SignUpScreen({Key? key, this.initialRole}) : super(key: key);

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _agree = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole == 'trader' ? 'trader' : 'user';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Phone verification state
  bool _showPhoneVerification = false;
  String? _phoneNumber;
  Map<String, dynamic>? _signupFormData;

  String _validatePhoneNumber(String phone) {
    // Remove spaces, dashes, parentheses
    String cleanPhone = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    
    // Allow leading + for international numbers
    if (cleanPhone.startsWith('+')) {
      cleanPhone = '+' + cleanPhone.substring(1).replaceAll(RegExp(r'\D'), '');
    } else {
      cleanPhone = cleanPhone.replaceAll(RegExp(r'\D'), '');
    }
    
    // E.164: + and 8-15 digits
    final e164Regex = RegExp(r'^\+?[1-9]\d{7,14}$');
    if (!e164Regex.hasMatch(cleanPhone)) {
      final localizations = AppLocalizations.of(context);
      return localizations?.translate('valid_phone_required') ?? 'Enter a valid international phone number';
    }
    
    return '';
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final localizations = AppLocalizations.of(context);
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations?.translate('agree_terms') ?? 'Please agree to Terms and Conditions'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate phone number if provided
    if (_phoneController.text.trim().isNotEmpty) {
      final phoneError = _validatePhoneNumber(_phoneController.text);
      if (phoneError.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(phoneError), backgroundColor: Colors.red),
        );
        return;
      }
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations?.translate('passwords_not_match') ?? 'Passwords do not match'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate password length
    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations?.translate('password_min_length') ?? 'Password must be at least 6 characters'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // If phone number is provided, use OTP verification flow (like web version)
      if (_phoneController.text.trim().isNotEmpty) {
        // Clean phone number
        String cleanPhone = _phoneController.text.replaceAll(RegExp(r'[\s\-()]'), '');
        if (cleanPhone.startsWith('+')) {
          cleanPhone = '+' + cleanPhone.substring(1).replaceAll(RegExp(r'\D'), '');
        } else {
          cleanPhone = cleanPhone.replaceAll(RegExp(r'\D'), '');
        }

        // Send OTP
        final otpResponse = await authService.sendOTP(cleanPhone, purpose: 'signup');
        
        if (otpResponse.success) {
          // Store form data and show phone verification
          setState(() {
            _phoneNumber = cleanPhone;
            _signupFormData = {
              'name': _nameController.text.trim(),
              'phone': cleanPhone,
              'email': _emailController.text.trim(),
              'city': _cityController.text.trim(),
              'password': _passwordController.text,
              'role': _selectedRole,
            };
            _showPhoneVerification = true;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(otpResponse.message), backgroundColor: Colors.red),
          );
        }
      } else {
        // No phone number - use email-based signup (fallback)
        final socketService = Provider.of<SocketService>(context, listen: false);
        
        await authService.signup(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          name: _nameController.text.trim(),
          role: _selectedRole,
        );

        // Connect to socket after successful signup
        socketService.handleAuthChange();

        // Navigate to home
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handlePhoneVerificationSuccess(String otpCode) async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final socketService = Provider.of<SocketService>(context, listen: false);
      
      final localizations = AppLocalizations.of(context);
      // Ensure we have a valid phone number
      if (_phoneNumber == null || _phoneNumber!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations?.translate('phone_required') ?? 'Phone number is required'), backgroundColor: Colors.red),
        );
        return;
      }
      
      // Read values directly from controllers to ensure we get the latest data
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final city = _cityController.text.trim();
      final password = _passwordController.text;
      
      // Create user account with verified phone and OTP code using signup method
      await authService.signup(
        name: name,
        phone: _phoneNumber!,
        password: password,
        otpCode: otpCode,
        email: email.isNotEmpty ? email : null,
        city: city.isNotEmpty ? city : null,
        role: _selectedRole,
      );

      // Connect to socket after successful signup
      socketService.handleAuthChange();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations?.translate('account_created_successfully') ?? 'Account created successfully!'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create account: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _showPhoneVerification = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    // If phone verification is needed, show the verification component
    if (_showPhoneVerification) {
      return _buildPhoneVerificationScreen();
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 25),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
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
                        onPressed: () {
                          Navigator.pop(context);
                        },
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

                SizedBox(height: 30),

                // Title
                Text(
                  localizations.signUp,
                  style: TextStyle(
                    fontSize: 28,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),

                // Role Selection
                Text(
                  localizations.translate('i_want_to_sign_up_as') ?? 'I want to sign up as:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(
                          localizations.translate('user') ?? 'User',
                          style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                        ),
                        value: 'user',
                        groupValue: _selectedRole,
                        onChanged: (value) {
                          setState(() {
                            _selectedRole = value!;
                          });
                        },
                        activeColor: AppTheme.primaryColor,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(
                          localizations.trader,
                          style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                        ),
                        value: 'trader',
                        groupValue: _selectedRole,
                        onChanged: (value) {
                          setState(() {
                            _selectedRole = value!;
                          });
                        },
                        activeColor: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),

                // Full Name
                _buildTextField(
                  context: context,
                  label: "${localizations.translate('name') ?? 'Full Name'}*",
                  controller: _nameController,
                  validator: (value) {
                    final localizations = AppLocalizations.of(context);
                    if (value == null || value.isEmpty) {
                      return localizations?.translate('name_required') ?? 'Please enter your full name';
                    }
                    return null;
                  },
                ),

                // Email
                _buildTextField(
                  context: context,
                  label: "${localizations.email}*",
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    final localizations = AppLocalizations.of(context);
                    if (value == null || value.isEmpty) {
                      return localizations?.translate('email_required') ?? 'Please enter your email address';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return localizations?.translate('invalid_email') ?? 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),

                // Phone number
                _buildTextField(
                  context: context,
                  label: localizations.translate('phone_number') ?? 'Phone number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),

                // City (Optional)
                _buildTextField(
                  context: context,
                  label: "${localizations.city} (${localizations.translate('optional') ?? 'Optional'})",
                  controller: _cityController,
                ),

                // Password
                _buildTextField(
                  context: context,
                  label: "${localizations.password}*",
                  controller: _passwordController,
                  obscure: _obscurePassword,
                  toggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
                  validator: (value) {
                    final localizations = AppLocalizations.of(context);
                    if (value == null || value.isEmpty) {
                      return localizations?.translate('password_required') ?? 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return localizations?.translate('password_min_length') ?? 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),

                // Confirm Password
                _buildTextField(
                  context: context,
                  label: "${localizations.translate('confirm_password') ?? 'Confirm password'}*",
                  controller: _confirmPasswordController,
                  obscure: _obscureConfirmPassword,
                  toggleVisibility: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  validator: (value) {
                    final localizations = AppLocalizations.of(context);
                    if (value == null || value.isEmpty) {
                      return localizations?.translate('confirm_password_required') ?? 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return localizations?.translate('passwords_not_match') ?? 'Passwords do not match';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 20),

                // Register Button
                Consumer<AuthService>(
                  builder: (context, authService, child) {
                    return Container(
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
                        onPressed: authService.isLoading ? null : _signUp,
                        child: authService.isLoading
                            ? CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              )
                            : Text(
                                localizations.register,
                                style: TextStyle(color: Colors.white, fontSize: 16),
                              ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 20),
                // Terms & Conditions Checkbox
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Shrink to content width
                    children: [
                      Checkbox(
                        value: _agree,
                        onChanged: (val) {
                          setState(() {
                            _agree = val!;
                          });
                        },
                        activeColor: AppTheme.primaryColor,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed('/terms');
                        },
                        child: Text(
                          localizations.translate('agree_terms_conditions') ?? 'I agree with Terms and Conditions',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.primaryColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneVerificationScreen() {
    return _PhoneVerificationWidget(
      phoneNumber: _phoneNumber!,
      onVerificationSuccess: _handlePhoneVerificationSuccess,
      onBack: () {
        setState(() {
          _showPhoneVerification = false;
          _phoneNumber = null;
          _signupFormData = null;
        });
      },
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    VoidCallback? toggleVisibility,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);
    // Detect if label contains *
    bool isRequired = label.contains('*');
    String cleanLabel = label.replaceAll('*', '');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(color: theme.textTheme.bodyLarge?.color),
        decoration: InputDecoration(
          label: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: cleanLabel,
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium?.color,
                    fontSize: 16,
                  ),
                ),
                if (isRequired)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: AppTheme.secondaryColor,
                      fontSize: 16,
                    ),
                  ),
              ],
            ),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          suffixIcon: toggleVisibility != null
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: theme.iconTheme.color,
                  ),
                  onPressed: toggleVisibility,
                )
              : null,
        ),
      ),
    );
  }

}

// Phone Verification Widget
class _PhoneVerificationWidget extends StatefulWidget {
  final String phoneNumber;
  final Function(String) onVerificationSuccess;
  final VoidCallback onBack;

  const _PhoneVerificationWidget({
    required this.phoneNumber,
    required this.onVerificationSuccess,
    required this.onBack,
  });

  @override
  _PhoneVerificationWidgetState createState() => _PhoneVerificationWidgetState();
}

class _PhoneVerificationWidgetState extends State<_PhoneVerificationWidget> {
  String _otpCode = '';
  int _otpTimer = 60;
  bool _isLoading = false;
  String? _error;
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    _startOTPTimer();
  }

  @override
  void dispose() {
    _otpControllers.forEach((c) => c.dispose());
    _otpFocusNodes.forEach((f) => f.dispose());
    super.dispose();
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
      final verifyResponse = await authService.verifyOTP(
        widget.phoneNumber,
        _otpCode,
        purpose: 'signup',
      );
      
      if (verifyResponse.success) {
        widget.onVerificationSuccess(_otpCode);
      } else {
        setState(() {
          _error = verifyResponse.message;
          _isLoading = false;
        });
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
      final otpResponse = await authService.sendOTP(widget.phoneNumber, purpose: 'signup');
      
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

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/rect_eng.png'),
            fit: BoxFit.cover,
            opacity: theme.brightness == Brightness.dark ? 0.3 : 1.0,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                      children: [
                        IconButton(
                          icon: Icon(
                            isArabic ? Icons.arrow_forward : Icons.arrow_back,
                            color: theme.iconTheme.color,
                          ),
                          onPressed: widget.onBack,
                        ),
                        Expanded(
                          child: Text(
                            localizations.translate('verify_phone') ?? 'Verify Phone Number',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.titleLarge?.color,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(width: 48),
                      ],
                    ),
                    SizedBox(height: 24),
                    Icon(Icons.phone, size: 64, color: AppTheme.primaryColor),
                    SizedBox(height: 16),
                    Text(
                      localizations.translate('we_sent_code_to'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _formatPhoneNumber(widget.phoneNumber),
                      style: TextStyle(fontWeight: FontWeight.bold),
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
                                localizations.translate('verify_phone') ?? 'Verify Phone Number',
                                style: TextStyle(color: Colors.white, fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
