import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/trader_service.dart';
import '../../models/app_models.dart';
import '../../models/ad_model.dart' hide Category, Platform;
import '../../l10n/app_localizations.dart';
import '../../utils/image_utils.dart';
import 'new_product.dart';

class TraderProducts extends StatefulWidget {
  const TraderProducts({Key? key}) : super(key: key);

  @override
  State<TraderProducts> createState() => _TraderProductsState();
}

class _TraderProductsState extends State<TraderProducts> {
  String _selectedTab = 'all';
  String _selectedCategory = 'all';
  String _selectedPlatform = 'all';
  String _sortBy = 'newest';
  int _currentPage = 1;
  bool _isLoading = false;
  String? _error;
  List<Product> _products = [];
  PaginatedResponse<Product>? _pagination;
  Product? _selectedProduct;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final traderService = Provider.of<TraderService>(context, listen: false);
      final status = _selectedTab != 'all' ? _selectedTab : null;
      
      final response = await traderService.getProducts(
        page: _currentPage,
        limit: 10,
        status: status,
      );

      setState(() {
        if (_currentPage == 1) {
          _products = response.data;
        } else {
          _products.addAll(response.data);
        }
        _pagination = response;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteProduct(String productId) async {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.dialogBackgroundColor,
        title: Text(loc.deleteProduct),
        content: Text(loc.deleteProductConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            child: Text(loc.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final traderService = Provider.of<TraderService>(context, listen: false);
        await traderService.deleteProduct(productId);
        _loadProducts();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.productDeletedSuccessfully)),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${loc.failedToDeleteProduct}: $e')),
        );
      }
    }
  }

  Future<void> _updateProductStatus(String productId, String newStatus) async {
    final loc = AppLocalizations.of(context)!;
    try {
      final traderService = Provider.of<TraderService>(context, listen: false);
      await traderService.updateProductStatus(productId, newStatus);
      _loadProducts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.productStatusUpdated)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${loc.failedToUpdateStatus}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final allCount = _products.length;
    final activeCount = _products.where((p) => p.status == 'active').length;
    final inactiveCount = _products.where((p) => p.status == 'inactive').length;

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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.ourProducts,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        loc.browseProductsSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.iconTheme.color?.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => NewProduct()),
                      ).then((result) {
                        if (result != null) _loadProducts();
                      });
                    },
                    icon: Icon(Icons.add),
                    label: Text(loc.addNewProduct),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Tabs
            Container(
              padding: EdgeInsets.all(16),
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
              child: Row(
                children: [
                  _buildTab(context, 'all', loc.allItems, allCount),
                  SizedBox(width: 12),
                  _buildTab(context, 'active', loc.active, activeCount),
                  SizedBox(width: 12),
                  _buildTab(context, 'inactive', loc.inactive, inactiveCount),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Products List
            if (_isLoading)
              Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: theme.colorScheme.primary),
              ))
            else if (_error != null)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                      SizedBox(height: 16),
                      Text('${loc.error}: $_error', style: theme.textTheme.bodyLarge),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadProducts,
                        child: Text(loc.retry),
                      ),
                    ],
                  ),
                ),
              )
            else if (_products.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: theme.iconTheme.color),
                      SizedBox(height: 16),
                      Text(loc.noProductsFound, style: theme.textTheme.bodyLarge),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => NewProduct()),
                          );
                        },
                        child: Text(loc.addNewProduct),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: [
                  ..._products.map((product) => _buildProductCard(context, product)),
                  if (_pagination != null && _pagination!.pagination.hasNextPage)
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _currentPage++);
                          _loadProducts();
                        },
                        child: Text(loc.loadMore),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, String id, String label, int count) {
    final theme = Theme.of(context);
    final isSelected = _selectedTab == id;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTab = id;
            _currentPage = 1;
          });
          _loadProducts();
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primary : theme.cardColor,
            borderRadius: BorderRadius.circular(8),
            border: isSelected ? null : Border.all(color: theme.dividerColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isSelected ? theme.colorScheme.onPrimary : theme.textTheme.bodyMedium?.color,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (count > 0) ...[
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? theme.colorScheme.onPrimary.withOpacity(0.2) : theme.dividerColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    count.toString(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isSelected ? theme.colorScheme.onPrimary : theme.textTheme.bodyMedium?.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final imageUrl = product.images.isNotEmpty ? product.images.first : '';
    final safeImage = imageUrl.trim().isNotEmpty
        ? imageUrl
        : 'assets/images/gm1.png';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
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
      child: Row(
        children: [
          // Product Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: theme.dividerColor,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ImageUtils.buildImageWidget(
                safeImage,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 16),
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  '${product.category} • ${product.platform}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.iconTheme.color?.withOpacity(0.7),
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: product.status == 'active'
                            ? theme.colorScheme.primary.withOpacity(0.15)
                            : theme.dividerColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.status == 'active' ? loc.active : loc.inactive,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: product.status == 'active'
                              ? theme.colorScheme.primary
                              : theme.textTheme.bodyMedium?.color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      '${product.price.toStringAsFixed(2)} ${product.currency}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Actions
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'view':
                  setState(() => _selectedProduct = product);
                  _showProductDetails();
                  break;
                case 'edit':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewProduct(product: product),
                    ),
                  ).then((result) {
                    if (result != null) _loadProducts();
                  });
                  break;
                case 'toggle':
                  _updateProductStatus(
                    product.id,
                    product.status == 'active' ? 'inactive' : 'active',
                  );
                  break;
                case 'delete':
                  _deleteProduct(product.id);
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'view', child: Text(loc.viewDetails)),
              PopupMenuItem(value: 'edit', child: Text(loc.edit)),
              PopupMenuItem(
                value: 'toggle',
                child: Text(product.status == 'active' ? loc.deactivate : loc.activate),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(loc.delete, style: TextStyle(color: theme.colorScheme.error)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showProductDetails() {
    if (_selectedProduct == null) return;
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.dialogBackgroundColor,
        title: Text(_selectedProduct!.name, style: theme.textTheme.titleLarge),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_selectedProduct!.images.isNotEmpty)
                Container(
                  height: 200,
                  width: double.infinity,
                  child: ImageUtils.buildImageWidget(
                    _selectedProduct!.images.first,
                    fit: BoxFit.cover,
                  ),
                ),
              SizedBox(height: 16),
              Text('${loc.description}: ${_selectedProduct!.description}', style: theme.textTheme.bodyMedium),
              SizedBox(height: 8),
              Text('${loc.categoryLabel}: ${_selectedProduct!.category}', style: theme.textTheme.bodyMedium),
              SizedBox(height: 8),
              Text('${loc.platformLabel}: ${_selectedProduct!.platform}', style: theme.textTheme.bodyMedium),
              SizedBox(height: 8),
              Text('${loc.price}: ${_selectedProduct!.price} ${_selectedProduct!.currency}', style: theme.textTheme.bodyMedium),
              SizedBox(height: 8),
              Text('${loc.statusLabel}: ${_selectedProduct!.status}', style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.close),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NewProduct(product: _selectedProduct),
                ),
              ).then((result) {
                if (result != null) _loadProducts();
              });
            },
            child: Text(loc.edit),
          ),
        ],
      ),
    );
  }
}
