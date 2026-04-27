import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/language_service.dart';
import '../../services/theme_service.dart';
import '../../widgets/language_theme_switcher.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/theme_utils.dart';

class TraderSettings extends StatefulWidget {
  const TraderSettings({Key? key}) : super(key: key);

  @override
  State<TraderSettings> createState() => _TraderSettingsState();
}

class _TraderSettingsState extends State<TraderSettings> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;
  int _passwordStrength = 0;

  Map<String, bool> _notificationSettings = {
    'emailNotifications': true,
    'pushNotifications': true,
    'orderUpdates': true,
    'chatMessages': true,
    'promotionalEmails': false,
  };

  Map<String, dynamic> _privacySettings = {
    'profileVisibility': 'public',
    'showOnlineStatus': true,
    'allowDirectMessages': true,
    'shareAnalytics': false,
  };

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _checkPasswordStrength(String password) {
    int strength = 0;
    if (password.length >= 8) strength++;
    if (RegExp(r'[a-z]').hasMatch(password)) strength++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength++;
    if (RegExp(r'[0-9]').hasMatch(password)) strength++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) strength++;
    setState(() => _passwordStrength = strength);
  }

  Future<void> _changePassword() async {
    final loc = AppLocalizations.of(context)!;
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.passwordsDoNotMatch)),
      );
      return;
    }

    if (_passwordStrength < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.passwordTooWeak)),
      );
      return;
    }

    setState(() => _isLoading = true);
    // TODO: Implement password change API
    await Future.delayed(Duration(seconds: 1));
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.passwordChangedSuccessfully)),
    );
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations?.settings ?? 'Settings',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.titleLarge?.color,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    localizations?.manageAccountSettings ?? 'Manage your account settings',
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Change Password
            _buildSection(
              localizations?.changePassword ?? 'Change Password',
              Icons.lock,
              [
                _buildPasswordField(
                  _currentPasswordController,
                  localizations?.currentPassword ?? 'Current Password',
                  _showCurrentPassword,
                  (value) => setState(() => _showCurrentPassword = value),
                ),
                _buildPasswordField(
                  _newPasswordController,
                  localizations?.newPassword ?? 'New Password',
                  _showNewPassword,
                  (value) => setState(() => _showNewPassword = value),
                  onChanged: _checkPasswordStrength,
                ),
                if (_newPasswordController.text.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: List.generate(5, (index) {
                            return Expanded(
                              child: Container(
                                margin: EdgeInsets.only(right: 4),
                                height: 4,
                                decoration: BoxDecoration(
                                  color: index < _passwordStrength
                                      ? _getPasswordStrengthColor()
                                      : Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            );
                          }),
                        ),
                        SizedBox(height: 4),
                        Text(
                          _getPasswordStrengthText(),
                          style: TextStyle(
                            fontSize: 12,
                            color: _getPasswordStrengthColor(),
                          ),
                        ),
                      ],
                    ),
                  ),
                _buildPasswordField(
                  _confirmPasswordController,
                  localizations?.confirmNewPassword ?? 'Confirm New Password',
                  _showConfirmPassword,
                  (value) => setState(() => _showConfirmPassword = value),
                ),
                if (_confirmPasswordController.text.isNotEmpty &&
                    _newPasswordController.text != _confirmPasswordController.text)
                  Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      localizations?.passwordsDoNotMatch ?? 'Passwords do not match',
                      style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _changePassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? CircularProgressIndicator(color: theme.colorScheme.onPrimary)
                        : Text(localizations?.changePassword ?? 'Change Password'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Notification Settings
            _buildSection(
              'Notification Settings',
              Icons.notifications,
              _notificationSettings.entries.map((entry) {
                return SwitchListTile(
                  title: Text(_formatSettingName(entry.key)),
                  subtitle: Text(_getSettingDescription(entry.key)),
                  value: entry.value,
                  onChanged: (value) {
                    setState(() => _notificationSettings[entry.key] = value);
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 16),

            // Language & Theme Settings
            _buildSection(
              AppLocalizations.of(context)?.translate('language_theme') ?? 'Language & Theme',
              Icons.settings,
              [
                LanguageThemeSettings(),
              ],
            ),
            SizedBox(height: 16),

            // Privacy Settings
            _buildSection(
              'Privacy Settings',
              Icons.privacy_tip,
              [
                DropdownButtonFormField<String>(
                  value: _privacySettings['profileVisibility'],
                  decoration: InputDecoration(
                    labelText: 'Profile Visibility',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'public', child: Text('Public')),
                    DropdownMenuItem(value: 'registered', child: Text('Registered Users Only')),
                    DropdownMenuItem(value: 'private', child: Text('Private')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _privacySettings['profileVisibility'] = value);
                    }
                  },
                ),
                SwitchListTile(
                  title: Text('Show Online Status'),
                  value: _privacySettings['showOnlineStatus'] as bool,
                  onChanged: (value) {
                    setState(() => _privacySettings['showOnlineStatus'] = value);
                  },
                ),
                SwitchListTile(
                  title: Text('Allow Direct Messages'),
                  value: _privacySettings['allowDirectMessages'] as bool,
                  onChanged: (value) {
                    setState(() => _privacySettings['allowDirectMessages'] = value);
                  },
                ),
                SwitchListTile(
                  title: Text('Share Analytics'),
                  value: _privacySettings['shareAnalytics'] as bool,
                  onChanged: (value) {
                    setState(() => _privacySettings['shareAnalytics'] = value);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.titleLarge?.color,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPasswordField(
    TextEditingController controller,
    String label,
    bool showPassword,
    Function(bool) onToggle, {
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: !showPassword,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(showPassword ? Icons.visibility : Icons.visibility_off),
            onPressed: () => onToggle(!showPassword),
          ),
        ),
      ),
    );
  }

  Color _getPasswordStrengthColor() {
    if (_passwordStrength <= 2) return Colors.red;
    if (_passwordStrength <= 3) return Colors.orange;
    if (_passwordStrength <= 4) return Colors.blue;
    return Colors.green;
  }

  String _getPasswordStrengthText() {
    if (_passwordStrength <= 2) return 'Weak';
    if (_passwordStrength <= 3) return 'Fair';
    if (_passwordStrength <= 4) return 'Good';
    return 'Strong';
  }

  String _formatSettingName(String key) {
    final spaced = key.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => ' ${match.group(1)}',
    );
    if (spaced.isEmpty) return key;
    if (spaced.isNotEmpty) {
      return spaced[0].toUpperCase() + spaced.substring(1);
    }
    return spaced;
  }

  String _getSettingDescription(String key) {
    switch (key) {
      case 'emailNotifications':
        return 'Receive notifications via email';
      case 'pushNotifications':
        return 'Receive push notifications';
      case 'orderUpdates':
        return 'Get notified about order status changes';
      case 'chatMessages':
        return 'Receive notifications for new chat messages';
      case 'promotionalEmails':
        return 'Receive promotional and marketing emails';
      default:
        return '';
    }
  }
}
