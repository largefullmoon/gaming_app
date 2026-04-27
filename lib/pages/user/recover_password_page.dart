import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'new_password_page.dart';

class RecoverPasswordPage extends StatefulWidget {
  const RecoverPasswordPage({Key? key}) : super(key: key);

  @override
  _RecoverPasswordPageState createState() => _RecoverPasswordPageState();
}

class _RecoverPasswordPageState extends State<RecoverPasswordPage> {
  final _emailOrPhoneController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _showOTPVerification = false;
  String? _emailOrPhone;
  String _otpCode = '';
  int _otpTimer = 60;
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _otpControllers.forEach((c) => c.dispose());
    _otpFocusNodes.forEach((f) => f.dispose());
    super.dispose();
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

  Future<void> _handleSendOTP() async {
    final emailOrPhone = _emailOrPhoneController.text.trim();
    if (emailOrPhone.isEmpty) {
      setState(() {
        _error = 'Please enter your email or phone number';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // Clean phone number if it's a phone
      String cleanEmailOrPhone = emailOrPhone;
      if (!emailOrPhone.contains('@')) {
        cleanEmailOrPhone = emailOrPhone.replaceAll(RegExp(r'[\s\-()]'), '');
        if (cleanEmailOrPhone.startsWith('+')) {
          cleanEmailOrPhone = '+' + cleanEmailOrPhone.substring(1).replaceAll(RegExp(r'\D'), '');
        } else {
          cleanEmailOrPhone = cleanEmailOrPhone.replaceAll(RegExp(r'\D'), '');
        }
      }

      final response = await authService.sendPasswordResetOTP(cleanEmailOrPhone);
      
      if (response.success) {
        setState(() {
          _emailOrPhone = cleanEmailOrPhone;
          _showOTPVerification = true;
          _otpTimer = 60;
          _isLoading = false;
        });
        _startOTPTimer();
      } else {
        setState(() {
          _error = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to send verification code: ${e.toString()}';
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

  void _handleOTPBackspace(int index) {
    if (_otpControllers[index].text.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpCode.length != 6) {
      setState(() {
        _error = 'Please enter the complete 6-digit code';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final verifyResponse = await authService.verifyPasswordResetOTP(_emailOrPhone!, _otpCode);
      
      if (verifyResponse.success) {
        // Navigate to new password page
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => NewPasswordPage(
              emailOrPhone: _emailOrPhone!,
              otpCode: _otpCode,
            ),
          ),
        );
      } else {
        setState(() {
          _error = verifyResponse.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Invalid verification code. Please try again.';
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
      final response = await authService.sendPasswordResetOTP(_emailOrPhone!);
      
      if (response.success) {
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
          _error = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to resend code: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showOTPVerification) {
      return _buildOTPVerificationScreen();
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/rect_eng.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            'Recover Password',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(width: 48),
                      ],
                    ),
                    SizedBox(height: 24),
                    Icon(Icons.email, size: 64, color: Color(0xFFF65F6F)),
                    SizedBox(height: 16),
                    Text(
                      'Enter your email or phone number to receive a verification code to reset your password.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    SizedBox(height: 24),
                    TextField(
                      controller: _emailOrPhoneController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'E-mail or Phone number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) {
                        // Format phone input if it's a phone number
                        if (!value.contains('@')) {
                          final formatted = _formatPhoneInput(value, _emailOrPhoneController.text);
                          if (formatted != value) {
                            _emailOrPhoneController.value = TextEditingValue(
                              text: formatted,
                              selection: TextSelection.collapsed(offset: formatted.length),
                            );
                          }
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
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ],
                    SizedBox(height: 24),
                    Consumer<AuthService>(
                      builder: (context, authService, child) {
                        return Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFF65F6F), Color(0xFFF78164)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextButton(
                            onPressed: (_isLoading || authService.isLoading) ? null : _handleSendOTP,
                            child: (_isLoading || authService.isLoading)
                                ? CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  )
                                : Text(
                                    'Continue',
                                    style: TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                          ),
                        );
                      },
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

  Widget _buildOTPVerificationScreen() {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/rect_eng.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back),
                          onPressed: () {
                            setState(() {
                              _showOTPVerification = false;
                              _emailOrPhone = null;
                              _otpCode = '';
                              _otpControllers.forEach((c) => c.clear());
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            'Verification Code',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(width: 48),
                      ],
                    ),
                    SizedBox(height: 24),
                    Icon(Icons.lock_outline, size: 64, color: Color(0xFFF65F6F)),
                    SizedBox(height: 16),
                    Text(
                      'Enter the OTP authentication code below',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) {
                        return Container(
                          width: 44,
                          height: 52,
                          margin: EdgeInsets.symmetric(horizontal: 4),
                          child: TextField(
                            controller: _otpControllers[index],
                            focusNode: _otpFocusNodes[index],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 1,
                            style: TextStyle(fontSize: 24),
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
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
                        style: TextStyle(color: Colors.red, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    SizedBox(height: 16),
                    Text(
                      _otpTimer > 0
                          ? "Didn't receive the code? Resend in ${_otpTimer}s"
                          : "Didn't receive the code?",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    if (_otpTimer == 0)
                      TextButton(
                        onPressed: _isLoading ? null : _resendOTP,
                        child: Text(
                          'Resend the code again',
                          style: TextStyle(color: Color(0xFFF65F6F)),
                        ),
                      ),
                    SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFF65F6F), Color(0xFFF78164)],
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
                                'Continue',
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
