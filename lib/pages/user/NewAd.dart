import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../services/ad_service.dart';
import '../../models/category_model.dart' as CategoryModel;
import '../../models/platform_model.dart' as PlatformModel;

class NewAdPage extends StatefulWidget {
  const NewAdPage({Key? key}) : super(key: key);

  @override
  _NewAdPageState createState() => _NewAdPageState();
}

class _NewAdPageState extends State<NewAdPage> {
  // Controllers
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  // State variables
  bool shipping = false;
  bool agreed = false;
  bool _isLoading = false;
  String? selectedLocation;
  String? selectedCategoryId;
  String? selectedPlatformId;
  
  // Lists from API
  List<CategoryModel.Category> categories = [];
  List<PlatformModel.Platform> platforms = [];
  List<String> locations = [
    'Riyadh, Saudi Arabia',
    'Jeddah, Saudi Arabia',
    'Dammam, Saudi Arabia',
    'Mecca, Saudi Arabia',
    'Medina, Saudi Arabia',
    'Tabuk, Saudi Arabia',
  ];
  
  // Image handling
  List<Uint8List> selectedImageBytes = [];
  List<XFile> selectedImageFiles = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadCategoriesAndPlatforms();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadCategoriesAndPlatforms() async {
    try {
      setState(() => _isLoading = true);
      final adService = Provider.of<AdService>(context, listen: false);
      
      // Load categories and platforms from API
      final loadedCategories = await adService.getCategories();
      final loadedPlatforms = await adService.getPlatforms();
      
      setState(() {
        categories = loadedCategories;
        platforms = loadedPlatforms;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Failed to load categories and platforms: ${e.toString()}');
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile>? pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles != null && pickedFiles.isNotEmpty) {
        setState(() {
          selectedImageBytes.clear();
          selectedImageFiles.clear();
        });
        
        // Limit to 8 images
        final limitedFiles = pickedFiles.take(8).toList();
        
        for (final file in limitedFiles) {
          final bytes = await file.readAsBytes();
          
          setState(() {
            selectedImageBytes.add(bytes);
            selectedImageFiles.add(file);
          });
        }
      }
    } catch (e) {
      _showErrorDialog('Failed to pick images: ${e.toString()}');
    }
  }

  Future<void> _pickSingleImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        
        setState(() {
          selectedImageBytes.insert(0, bytes);
          selectedImageFiles.insert(0, pickedFile);
          
          // Limit to 8 images
          if (selectedImageBytes.length > 8) {
            selectedImageBytes.removeLast();
            selectedImageFiles.removeLast();
          }
        });
      }
    } catch (e) {
      _showErrorDialog('Failed to pick image: ${e.toString()}');
    }
  }

  void _removeImage(int index) {
    setState(() {
      selectedImageBytes.removeAt(index);
      selectedImageFiles.removeAt(index);
    });
  }

  Future<void> _createAd() async {
    if (!_formKey.currentState!.validate()) return;
    if (!agreed) {
      _showErrorDialog('Please agree to Terms and Conditions');
      return;
    }
    if (selectedCategoryId == null) {
      _showErrorDialog('Please select a category');
      return;
    }
    if (selectedPlatformId == null) {
      _showErrorDialog('Please select a platform');
      return;
    }
    if (selectedImageFiles.isEmpty) {
      _showErrorDialog('Please add at least one image');
      return;
    }

    try {
      setState(() => _isLoading = true);
      
      final adService = Provider.of<AdService>(context, listen: false);
      
      // Create the ad using multipart/form-data (real files)
      await adService.createUserAdMultipart(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        category: selectedCategoryId!,
        platform: selectedPlatformId!,
        images: selectedImageFiles,
        location: selectedLocation,
        condition: 'New',
        type: shipping ? 'Delivery' : 'Pickup',
        quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
        features: [],
      );
      
      setState(() => _isLoading = false);
      
      // Show success message and navigate back
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ad created successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      
      Navigator.pop(context, true); // Return true to indicate success
      
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Failed to create ad: ${e.toString()}');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && categories.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('New ad', style: TextStyle(color: Colors.black)),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CircularProgressIndicator(color: Colors.red)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('New ad', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upload Cover Photo
              GestureDetector(
                onTap: _pickSingleImage,
                child: DottedBox(
                  icon: Icons.add_photo_alternate,
                  label: selectedImageFiles.isNotEmpty 
                    ? 'Cover Photo Added (${selectedImageFiles.length}/8)' 
                    : 'Upload Cover Photo',
                ),
              ),

              // Show selected images
              if (selectedImageBytes.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: selectedImageBytes.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: MemoryImage(selectedImageBytes[index]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => _removeImage(index),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 24),
              const Text("Item Information", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              _buildTextField("Item Name", controller: _titleController, required: true),

              // Price field with note
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField("Price (SAR)", controller: _priceController, 
                    keyboardType: TextInputType.number, required: true),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, top: 4),
                    child: Text(
                      "* Price should include all taxes and fees",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),

              // Location dropdown
              const SizedBox(height: 6),
              _buildDropdown("Select location", selectedLocation, locations, (value) {
                setState(() {
                  selectedLocation = value;
                });
              }),

              const SizedBox(height: 24),
              const Text("Shipping Information", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              _buildTextField("Quantity", controller: _quantityController, keyboardType: TextInputType.number),

              const SizedBox(height: 24),
              const Text("Other Details", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              _buildCategoryDropdown(),
              const SizedBox(height: 8),
              _buildPlatformDropdown(),
              const SizedBox(height: 8),
              _buildTextField("Description", controller: _descriptionController, maxLines: 4, required: true),

              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImages,
                child: const DottedBox(icon: Icons.upload, label: 'Upload More Photos'),
              ),
              const SizedBox(height: 4),
              const Text(
                "Only you can add up to 8 photos",
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),

              const SizedBox(height: 24),
              _buildDeliveryOption(
                title: "Send with shipping company",
                selected: shipping,
                onChanged: (val) => setState(() => shipping = val),
              ),

              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: agreed,
                    onChanged: (val) => setState(() => agreed = val!),
                  ),
                  const Text("I agree with "),
                  const Text(
                    "Terms and Conditions",
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () {
                        // Save as draft logic here
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 2),
                        foregroundColor: Colors.red,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text("Save", style: TextStyle(fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_isLoading || !agreed) ? null : _createAd,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "Post",
                            style: TextStyle(color: Colors.white, fontSize: 20),
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, {
    int maxLines = 1, 
    TextEditingController? controller,
    TextInputType keyboardType = TextInputType.text,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: required ? (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required';
          }
          if (keyboardType == TextInputType.number) {
            if (double.tryParse(value) == null) {
              return 'Please enter a valid number';
            }
          }
          return null;
        } : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDropdown(String hint, String? selectedValue, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        isExpanded: true,
        value: selectedValue,
        hint: Text(hint, style: const TextStyle(fontSize: 14)),
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        isExpanded: true,
        value: selectedCategoryId,
        hint: const Text("Choose Categories", style: TextStyle(fontSize: 14)),
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: categories.map((CategoryModel.Category category) {
          return DropdownMenuItem<String>(
            value: category.id,
            child: Text(category.name),
          );
        }).toList(),
        onChanged: (String? value) {
          setState(() {
            selectedCategoryId = value;
          });
        },
      ),
    );
  }

  Widget _buildPlatformDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        isExpanded: true,
        value: selectedPlatformId,
        hint: const Text("Choose Platform", style: TextStyle(fontSize: 14)),
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: platforms.map((PlatformModel.Platform platform) {
          return DropdownMenuItem<String>(
            value: platform.id,
            child: Text(platform.name),
          );
        }).toList(),
        onChanged: (String? value) {
          setState(() {
            selectedPlatformId = value;
          });
        },
      ),
    );
  }

  Widget _buildDeliveryOption({
    required String title,
    required bool selected,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!selected),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? Colors.red.shade50 : Colors.white,
          border: Border.all(
            color: selected ? Colors.red : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              onChanged: (val) => onChanged(val!),
              activeColor: Colors.red,
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}

class DottedBox extends StatelessWidget {
  final IconData icon;
  final String label;

  const DottedBox({Key? key, required this.icon, required this.label}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade300,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade50,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: Colors.grey),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}