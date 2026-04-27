import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/NavBar.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../models/user_model.dart';
import '../../l10n/app_localizations.dart';
import 'dart:io';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gaming Marketplace',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: MyProfilePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
class MyProfilePage extends StatefulWidget {
  const MyProfilePage({Key? key}) : super(key: key);

  @override
  State<MyProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<MyProfilePage> {
  String currentProfileImage = 'assets/images/idimage.png';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isShippingEditing = false;
  User? _currentUser;
  
  // Image picker and avatar selection
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImageFile;
  String _selectedAvatar = '';
  
  // Controllers for editable fields
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _regionController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _streetController = TextEditingController();
  final _buildNumberController = TextEditingController();
  final _postalCodeController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    // Dispose all controllers
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _regionController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _streetController.dispose();
    _buildNumberController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      setState(() => _isLoading = true);
      
      final authService = Provider.of<AuthService>(context, listen: false);
      final userService = Provider.of<UserService>(context, listen: false);
      
      // Get current user data
      _currentUser = authService.currentUser;
      
      if (_currentUser != null) {
        // Load additional profile data if needed
        await userService.getProfile();
        
        // Populate controllers with current data
        _nameController.text = _currentUser?.name ?? '';
        _emailController.text = _currentUser?.email ?? '';
        _phoneController.text = _currentUser?.phone ?? '';
        
        // Set profile image if available
        if (_currentUser?.profileImage != null && _currentUser!.profileImage!.isNotEmpty) {
          currentProfileImage = _currentUser!.profileImage!;
        }
      }
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.failedToLoadProfile}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateProfile() async {
    try {
      setState(() => _isLoading = true);
      
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // Determine what to send for profile image
      String? profileImageToUpdate;
      String? avatarToUpdate;
      
      if (_selectedImageFile != null) {
        // If user selected a custom image
        profileImageToUpdate = _selectedImageFile!.path;
      } else if (_selectedAvatar.isNotEmpty) {
        // If user selected an avatar
        avatarToUpdate = _selectedAvatar;
      }
      
      await authService.updateProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        avatar: avatarToUpdate,
        profileImage: profileImageToUpdate,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profileUpdatedSuccessfully)),
      );
      
      setState(() => _isEditing = false);
      await _loadUserProfile(); // Reload profile data
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.failedToUpdateProfile}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Image picker methods
  Future<void> _pickImageFromCamera() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedImageFile = File(pickedFile.path);
          _selectedAvatar = ''; // Clear avatar selection
          currentProfileImage = pickedFile.path;
        });
        
        // Save the image selection to backend
        await _updateProfileWithAvatar();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.failedToPickImageCamera)),
      );
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedImageFile = File(pickedFile.path);
          _selectedAvatar = ''; // Clear avatar selection
          currentProfileImage = pickedFile.path;
        });
        
        // Save the image selection to backend
        await _updateProfileWithAvatar();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.failedToPickImageGallery)),
      );
    }
  }

  void _showImagePickerDialog() {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20),
          color: theme.scaffoldBackgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loc.selectProfilePicture,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _pickImageFromCamera();
                        },
                        icon: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.camera_alt, color: theme.colorScheme.onPrimary, size: 24),
                        ),
                      ),
                      Text(loc.camera, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                  Column(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _pickImageFromGallery();
                        },
                        icon: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.photo_library, color: theme.colorScheme.onPrimary, size: 24),
                        ),
                      ),
                      Text(loc.gallery, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateShippingInfo() async {
    try {
      setState(() => _isLoading = true);
      
      // Here you would normally call an API to update shipping info
      // For now, we'll just simulate success
      await Future.delayed(Duration(milliseconds: 500));
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.shippingInfoUpdatedSuccessfully)),
      );
      
      setState(() => _isShippingEditing = false);
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.failedToUpdateShippingInfo}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateProfileWithAvatar() async {
    try {
      setState(() => _isLoading = true);
      
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // Determine what to send for profile image
      String? profileImageToUpdate;
      String? avatarToUpdate;
      
      if (_selectedImageFile != null) {
        // If user selected a custom image
        profileImageToUpdate = _selectedImageFile!.path;
      } else if (_selectedAvatar.isNotEmpty) {
        // If user selected an avatar
        avatarToUpdate = _selectedAvatar;
      }
      
      await authService.updateProfile(
        avatar: avatarToUpdate,
        profileImage: profileImageToUpdate,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.profilePictureUpdatedSuccessfully)),
      );
      
      await _loadUserProfile(); // Reload profile data
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.failedToUpdateProfilePicture}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  // List of avatar images - add your actual image names here
  final List<String> avatarImages = [
    'assets/images/profile/av1.png',
    'assets/images/profile/av2.png',
    'assets/images/profile/av3.png',
    'assets/images/profile/av4.png',
    'assets/images/profile/av5.png',
    'assets/images/profile/av6.png',
    'assets/images/profile/av7.png',
    'assets/images/profile/av8.png',
    // Add more avatar images as needed
  ];

  void _showAvatarChangeDialog(String newAvatarPath) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            color: theme.scaffoldBackgroundColor,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  loc.changeAvatarConfirm,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Text(
                  loc.changeAvatarDescription,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.iconTheme.color),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          loc.no,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          setState(() {
                            _selectedAvatar = newAvatarPath;
                            _selectedImageFile = null;
                            currentProfileImage = newAvatarPath;
                          });
                          Navigator.of(context).pop();
                          await _updateProfileWithAvatar();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          loc.yes,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: NavBar(currentRoute: 'profile'),
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.iconTheme.color),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          loc.profile,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.iconTheme.color,
            fontWeight: FontWeight.w400,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: _isLoading && _currentUser == null
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
       // padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.primary,
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: _selectedImageFile != null
                              ? Image.file(
                                  _selectedImageFile!,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  currentProfileImage,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: theme.cardColor,
                                      child: Icon(Icons.person, size: 50, color: theme.iconTheme.color),
                                    );
                                  },
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _showImagePickerDialog,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.edit,
                              color: theme.colorScheme.onPrimary,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _currentUser?.name ?? loc.loading,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _currentUser?.email ?? loc.loading,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.iconTheme.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Personal Information Section
            _buildSectionHeader(loc.personalInfo, () {
              if (_isEditing) {
                _updateProfile();
              } else {
                setState(() => _isEditing = true);
              }
            }, showSave: _isEditing),
            const SizedBox(height: 15),
            Container(
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: theme.dividerColor.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _isEditing 
                    ? _buildEditableInfoItem(Icons.person, loc.fullName, _nameController)
                    : _buildInfoItem(Icons.person, _currentUser?.name ?? loc.loading),
                  SizedBox(height: 10),
                  _isEditing 
                    ? _buildEditableInfoItem(Icons.email, loc.email, _emailController)
                    : _buildInfoItem(Icons.email, _currentUser?.email ?? loc.loading),
                  SizedBox(height: 10),
                  _isEditing 
                    ? _buildEditableInfoItem(Icons.phone, loc.phone, _phoneController)
                    : _buildInfoItem(Icons.phone, _currentUser?.phone ?? loc.loading),
                  if (_isEditing) ...[
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() => _isEditing = false);
                              _loadUserProfile();
                            },
                            child: Text(loc.cancel),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _updateProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                            ),
                            child: _isLoading 
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(loc.save),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Shipping Information Section
            _buildSectionHeader(loc.shippingInformation, () {
              if (_isShippingEditing) {
                _updateShippingInfo();
              } else {
                setState(() => _isShippingEditing = true);
              }
            }, showSave: _isShippingEditing),
            const SizedBox(height: 15),
            Container(
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: theme.dividerColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _isShippingEditing
                      ? _buildEditableInfoItem(Icons.location_on, loc.region, _regionController)
                      : _buildInfoItem(Icons.location_on, '${loc.region}: ${_regionController.text.isEmpty ? loc.notSet : _regionController.text}'),
                  SizedBox(height: 10),
                  _isShippingEditing
                      ? _buildEditableInfoItem(Icons.location_city, loc.city, _cityController)
                      : _buildInfoItem(Icons.location_city, '${loc.city}: ${_cityController.text.isEmpty ? loc.notSet : _cityController.text}'),
                  SizedBox(height: 10),
                  _isShippingEditing
                      ? _buildEditableInfoItem(Icons.place, loc.district, _districtController)
                      : _buildInfoItem(Icons.place, '${loc.district}: ${_districtController.text.isEmpty ? loc.notSet : _districtController.text}'),
                  SizedBox(height: 10),
                  _isShippingEditing
                      ? _buildEditableInfoItem(Icons.home, loc.street, _streetController)
                      : _buildInfoItem(Icons.home, '${loc.street}: ${_streetController.text.isEmpty ? loc.notSet : _streetController.text}'),
                  SizedBox(height: 10),
                  _isShippingEditing
                      ? _buildEditableInfoItem(Icons.business, loc.buildingNumber, _buildNumberController)
                      : _buildInfoItem(Icons.business, '${loc.buildingNumber}: ${_buildNumberController.text.isEmpty ? loc.notSet : _buildNumberController.text}'),
                  SizedBox(height: 10),
                  _isShippingEditing
                      ? _buildEditableInfoItem(Icons.markunread_mailbox, loc.postalCode, _postalCodeController)
                      : _buildInfoItem(Icons.markunread_mailbox, '${loc.postalCode}: ${_postalCodeController.text.isEmpty ? loc.notSet : _postalCodeController.text}'),
                  
                  if (_isShippingEditing) ...[
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() => _isShippingEditing = false);
                            },
                            child: Text(loc.cancel),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _updateShippingInfo,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                            ),
                            child: _isLoading 
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(loc.save),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Privacy Setting Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                loc.privacySetting,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.lock, color: theme.iconTheme.color, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    '••••••••••',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.iconTheme.color,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      print('Change password');
                    },
                    child: Text(
                      loc.changePassword,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

             const SizedBox(height: 25),

            // Avatars Section
            Center(
              child: Text(
                loc.avatars,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 15),
            Container(
              height: 90,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [theme.colorScheme.primary, theme.colorScheme.primary.withOpacity(0.8)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: avatarImages.length,
                padding: EdgeInsets.symmetric(horizontal: 10),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      _showAvatarChangeDialog(avatarImages[index]);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 15),
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.dividerColor,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          avatarImages[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: theme.cardColor,
                              child: Icon(
                                Icons.person,
                                color: theme.iconTheme.color,
                                size: 30,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            )

          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onEdit, {bool showSave = false}) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      margin: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  showSave ? Icons.save : Icons.edit,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  showSave ? loc.save : loc.edit,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableInfoItem(IconData icon, String label, TextEditingController controller) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(
            icon,
            color: theme.iconTheme.color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: theme.dividerColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
                labelStyle: TextStyle(color: theme.iconTheme.color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(
            icon,
            color: theme.iconTheme.color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.textTheme.bodyLarge?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

}