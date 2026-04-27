import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../services/trader_service.dart';
import '../../services/ad_service.dart';
import '../../models/app_models.dart';
import '../../models/category_model.dart' as CategoryModel;
import '../../models/platform_model.dart' as PlatformModel;
import '../../l10n/app_localizations.dart';

class NewProduct extends StatefulWidget {
  final Product? product;

  const NewProduct({Key? key, this.product}) : super(key: key);

  @override
  State<NewProduct> createState() => _NewProductState();
}

class _NewProductState extends State<NewProduct> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _weightController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;
  bool _isDraft = false;
  String? _selectedCategoryId;
  String? _selectedPlatformId;
  String _condition = 'new';

  List<CategoryModel.Category> _categories = [];
  List<PlatformModel.Platform> _platforms = [];
  List<Uint8List> _imageBytes = [];
  List<XFile> _imageFiles = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _descriptionController.text = widget.product!.description;
      _selectedCategoryId = widget.product!.category;
      _selectedPlatformId = widget.product!.platform;
    }
    _loadCategoriesAndPlatforms();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _weightController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadCategoriesAndPlatforms() async {
    try {
      final adService = Provider.of<AdService>(context, listen: false);
      final results = await Future.wait([
        adService.getCategories(),
        adService.getPlatforms(),
      ]);
      setState(() {
        _categories = results[0] as List<CategoryModel.Category>;
        _platforms = results[1] as List<PlatformModel.Platform>;
      });
    } catch (e) {
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${loc.failedToLoadCategories}: $e')),
      );
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile>? pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles != null && pickedFiles.isNotEmpty) {
        setState(() {
          _imageBytes.clear();
          _imageFiles.clear();
        });
        for (final file in pickedFiles.take(8)) {
          final bytes = await file.readAsBytes();
          setState(() {
            _imageBytes.add(bytes);
            _imageFiles.add(file);
          });
        }
      }
    } catch (e) {
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${loc.failedToPickImages}: $e')),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageBytes.removeAt(index);
      _imageFiles.removeAt(index);
    });
  }

  Future<void> _submitProduct() async {
    final loc = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.pleaseSelectCategory)),
      );
      return;
    }
    if (_selectedPlatformId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.pleaseSelectPlatform)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final traderService = Provider.of<TraderService>(context, listen: false);

      final imageUrls = <String>[];

      if (widget.product == null) {
        await traderService.createProduct(
          name: _nameController.text,
          description: _descriptionController.text,
          price: double.parse(_priceController.text),
          category: _selectedCategoryId!,
          platform: _selectedPlatformId!,
          images: imageUrls,
        );
      } else {
        await traderService.updateProduct(
          productId: widget.product!.id,
          name: _nameController.text,
          description: _descriptionController.text,
          price: double.parse(_priceController.text),
          category: _selectedCategoryId,
          platform: _selectedPlatformId,
          images: imageUrls.isNotEmpty ? imageUrls : null,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.product == null ? loc.productCreatedSuccessfully : loc.productUpdatedSuccessfully)),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.product == null ? loc.failedToCreateProduct : loc.failedToUpdateProduct}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.product == null ? loc.addNewProduct : loc.editProduct),
        actions: [
          if (widget.product == null)
            TextButton(
              onPressed: () {
                setState(() => _isDraft = true);
                _submitProduct();
              },
              child: Text(loc.saveDraft, style: TextStyle(color: theme.colorScheme.onPrimary)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Images Section
              _buildImageSection(context),
              SizedBox(height: 24),

              // Product Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: '${loc.itemName} *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty ?? true ? loc.required : null,
              ),
              SizedBox(height: 16),

              // Price
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: '${loc.price} *',
                  border: OutlineInputBorder(),
                  prefixText: 'SAR ',
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? loc.required : null,
              ),
              SizedBox(height: 16),

              // Category
              DropdownButtonFormField<String>(
                value: _selectedCategoryId,
                decoration: InputDecoration(
                  labelText: '${loc.categoryLabel} *',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((cat) => DropdownMenuItem(
                  value: cat.id,
                  child: Text(cat.name),
                )).toList(),
                onChanged: (value) => setState(() => _selectedCategoryId = value),
                validator: (value) => value == null ? loc.required : null,
              ),
              SizedBox(height: 16),

              // Platform
              DropdownButtonFormField<String>(
                value: _selectedPlatformId,
                decoration: InputDecoration(
                  labelText: '${loc.platformLabel} *',
                  border: OutlineInputBorder(),
                ),
                items: _platforms.map((plat) => DropdownMenuItem(
                  value: plat.id,
                  child: Text(plat.name),
                )).toList(),
                onChanged: (value) => setState(() => _selectedPlatformId = value),
                validator: (value) => value == null ? loc.required : null,
              ),
              SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: '${loc.description} *',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) => value?.isEmpty ?? true ? loc.required : null,
              ),
              SizedBox(height: 16),

              // Quantity
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: loc.quantity,
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),

              // Condition
              DropdownButtonFormField<String>(
                value: _condition,
                decoration: InputDecoration(
                  labelText: 'Condition',
                  border: OutlineInputBorder(),
                ),
                items: ['new', 'used', 'refurbished'].map((cond) => DropdownMenuItem(
                  value: cond,
                  child: Text(cond.toUpperCase()),
                )).toList(),
                onChanged: (value) => setState(() => _condition = value ?? 'new'),
              ),
              SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: theme.colorScheme.onPrimary)
                      : Text(widget.product == null ? loc.sendForAdminReview : loc.editProduct),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.productImages,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
        SizedBox(height: 12),
        if (_imageBytes.isEmpty)
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: theme.dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate, size: 48, color: theme.iconTheme.color),
                  SizedBox(height: 8),
                  Text(loc.tapToAddImages, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _imageBytes.length + (_imageBytes.length < 8 ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < _imageBytes.length) {
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: MemoryImage(_imageBytes[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        icon: Icon(Icons.close, color: theme.colorScheme.onPrimary),
                        onPressed: () => _removeImage(index),
                        style: IconButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          padding: EdgeInsets.all(4),
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.add, size: 32, color: theme.iconTheme.color),
                  ),
                );
              }
            },
          ),
      ],
    );
  }
}
