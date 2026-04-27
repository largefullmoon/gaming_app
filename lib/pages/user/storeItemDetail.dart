import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gaming_app/pages/user/GameStore.dart';
import 'package:gaming_app/pages/user/mycart.dart';
import '../../services/ad_service.dart';
import '../../services/user_service.dart';
import '../../services/auth_service.dart';
import '../../services/favorites_service.dart';
import '../../services/cart_service.dart';
import '../../services/chat_service.dart';
import '../../services/review_service.dart';
import '../../models/ad_model.dart';
import '../../utils/widgets.dart';
import '../../utils/helpers.dart';
import '../../widgets/review_widgets.dart';
import '../../screens/checkout_screen.dart';
import '../../config/api_config.dart';
import '../../l10n/app_localizations.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Store Detail',
      debugShowCheckedModeBanner: false,
      home: StoreDetailPage(),
    );
  }
}

class StoreDetailPage extends StatefulWidget {
  final String? adId;
  final Ad? ad;
  
  const StoreDetailPage({Key? key, this.adId, this.ad}) : super(key: key);

  @override
  _StoreDetailPageState createState() => _StoreDetailPageState();
}

class _StoreDetailPageState extends State<StoreDetailPage> with WidgetsBindingObserver {
  bool _isLoading = true;
  Ad? _currentAd;
  PageController _pageController = PageController();
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAdDetails();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh ad details when app comes back to foreground
      _loadAdDetails(forceRefresh: true);
    }
  }

  Future<void> _loadAdDetails({bool forceRefresh = false}) async {
    try {
      setState(() => _isLoading = true);
      
      if (widget.ad != null && !forceRefresh) {
        _currentAd = widget.ad;
      } else if (widget.adId != null) {
        final adService = Provider.of<AdService>(context, listen: false);
        _currentAd = await adService.getAdDetails(widget.adId!);
      }
      
    } catch (e) {
      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${loc?.failedToLoadAdDetails ?? 'Failed to load ad details'}: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleFavorite() async {
    if (_currentAd == null) return;
    
    try {
      final favoritesService = Provider.of<FavoritesService>(context, listen: false);
      await favoritesService.toggleFavorite(_currentAd!.id);
      
    } catch (e) {
      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${loc?.failedToUpdateFavorite ?? 'Failed to update favorite'}: $e')),
      );
    }
  }

  String _formatDate(DateTime date, AppLocalizations loc) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? loc.dayAgo : loc.daysAgo}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? loc.hourAgo : loc.hoursAgo}';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? loc.minuteAgo : loc.minutesAgo}';
    } else {
      return loc.justNow;
    }
  }

  Future<void> _addToCart() async {
    if (_currentAd == null) return;
    
    try {
      final cartService = Provider.of<CartService>(context, listen: false);
      final success = await cartService.addToCart(_currentAd!.id);
      
      if (success) {
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.addedToCart),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: loc.viewCart,
              textColor: Colors.white,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MyCartPage()),
                );
              },
            ),
          ),
        );
      } else {
        final locFail = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cartService.errorMessage ?? locFail.failedToAddToCart),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Cart error: $e');
      final locCatch = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(locCatch.addedToCart),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: locCatch.viewCart,
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MyCartPage()),
              );
            },
          ),
        ),
      );
    }
  }

  Future<void> _buyNow() async {
    if (_currentAd == null) return;
    
    // Show purchase options dialog
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              loc.purchaseOptions,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 20),
            
            // Buy Now with Moyasar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _buyNowWithPayment();
                },
                icon: const Icon(Icons.payment),
                label: Text(loc.buyNowWithPayment),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE57373),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            
            // Add to Cart
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _addToCartAndNavigate();
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(loc.addToCart),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _buyNowWithPayment() async {
    if (_currentAd == null) return;
    
    try {
      // Web-version behavior: add to cart -> checkout (payment session via /api/user/checkout)
      final cartService = Provider.of<CartService>(context, listen: false);
      final success = await cartService.addToCart(_currentAd!.id);

      if (!success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cartService.errorMessage ?? AppLocalizations.of(context)!.failedToAddToCart),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      await cartService.loadCart();

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => CheckoutScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.errorInitiatingPayment}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _addToCartAndNavigate() async {
    if (_currentAd == null) return;
    
    try {
      final cartService = Provider.of<CartService>(context, listen: false);
      final success = await cartService.addToCart(_currentAd!.id);
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.itemAddedToCartSuccessfully),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to cart page
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MyCartPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cartService.errorMessage ?? AppLocalizations.of(context)!.failedToAddToCart),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.errorAddingToCart}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showExpandedImage(int initialIndex) {
    if (_currentAd == null || _currentAd!.images.isEmpty) return;
    final n = _currentAd!.images.length;
    final i = initialIndex.clamp(0, n - 1);
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (context) => _ProductImageGallery(
          urls: List<String>.from(_currentAd!.images),
          initialIndex: i,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: theme.primaryColor))
          : _currentAd == null
              ? Center(
                  child: Text(
                    loc.adNotFound,
                    style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => _loadAdDetails(forceRefresh: true),
                  child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main image slider with page indicator
            Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    if (_currentAd!.images.isNotEmpty) {
                      _showExpandedImage(_currentImageIndex);
                    }
                  },
                  child: Container(
                    height: 400,
                    width: double.infinity,
                    color: theme.colorScheme.surfaceContainerHighest.withOpacity(isDark ? 0.4 : 0.9),
                    child: _currentAd!.images.isNotEmpty
                        ? PageView.builder(
                            controller: _pageController,
                            itemCount: _currentAd!.images.length,
                            onPageChanged: (index) {
                              setState(() {
                                _currentImageIndex = index;
                              });
                            },
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: CachedNetworkImage(
                                    imageUrl: _currentAd!.images[index],
                                    fit: BoxFit.contain,
                                    placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                    errorWidget: (context, url, error) => Image.asset(
                                      'assets/images/img_6.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        : Image.asset(
                            'assets/images/img_6.png',
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
                
                // Back Icon Positioned
                Positioned(
                  top: 30,
                  left: 0,
                  right: 0,
                  child: Row(
                    children: [
                      SizedBox(height: 25),
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      Expanded(
                        child: Text(
                          _currentAd?.title ?? loc.productDetails,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                offset: Offset(1, 1),
                                blurRadius: 2,
                                color: Colors.black54,
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 48), // To balance the back button
                    ],
                  ),
                ),

                // Page indicator dots
                if (_currentAd!.images.length > 1)
                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _currentAd!.images.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _currentImageIndex
                                ? Colors.white
                                : Colors.white.withOpacity(0.4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            if (_currentAd!.images.length > 1)
              SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  itemCount: _currentAd!.images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final selected = i == _currentImageIndex;
                    return GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                        );
                        setState(() => _currentImageIndex = i);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? theme.colorScheme.primary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: _currentAd!.images[i],
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => Container(
                              width: 68,
                              height: 68,
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: Icon(Icons.image_not_supported, color: theme.iconTheme.color),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Details Card
            Container(
              padding: const EdgeInsets.all(6),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : Colors.grey).withOpacity(isDark ? 0.3 : 0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Game Image
                  Padding(
                    padding: const EdgeInsets.only(top: 10), // Space above the image
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _currentAd!.images.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: _currentAd!.images.first,
                              width: 100,
                              height: 180,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => Container(
                                width: 100,
                                height: 180,
                                color: theme.cardColor.withOpacity(0.5),
                                child: Icon(Icons.image, color: (theme.iconTheme.color ?? Colors.grey).withOpacity(0.5)),
                              ),
                              errorWidget: (context, url, error) => Image.asset(
                                'assets/images/img_6.png',
                                width: 100,
                                height: 180,
                                fit: BoxFit.contain,
                              ),
                            )
                          : Image.asset(
                              'assets/images/img_6.png',
                              width: 100,
                              height: 180,
                              fit: BoxFit.contain,
                            ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Game Details
                  Expanded(
                    child: Column(

                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 25),
                        Text(
                          _currentAd?.title ?? loc.productName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: theme.textTheme.titleLarge?.color,
                          ),
                        ),
                        const SizedBox(height: 4),

                        Row(
                          children: [
                            const Icon(Icons.person, size: 16, color: Colors.blue),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                  context, 
                                  '/gamestore',
                                  arguments: {
                                    'sellerId': _currentAd?.sellerId ?? _currentAd?.seller?.id,
                                    'sellerName': _currentAd?.sellerName ?? _currentAd?.seller?.name ?? loc.storeName,
                                    'sellerData': {
                                      'name': _currentAd?.sellerName ?? _currentAd?.seller?.name ?? loc.storeName,
                                      'rating': _currentAd?.seller?.rating ?? 4.8,
                                      'verified': _currentAd?.seller?.verified ?? _currentAd?.sellerVerified ?? true,
                                      'location': _currentAd?.location ?? 'Riyadh, Saudi Arabia',
                                    },
                                  },
                                );
                              },
                              child: Text(
                                _currentAd?.sellerName ?? loc.storeName,
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontSize: 14,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.verified, size: 16, color: Colors.blue),
                          ],
                        ),

                        const SizedBox(height: 4),
                        Text(
                            _currentAd?.location ?? loc.translate('na'),
                            style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 14)),
                        const SizedBox(height: 8),

                        GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => ReviewsBottomSheet(
                                adId: _currentAd!.id!,
                                adTitle: _currentAd!.title,
                                onReviewAdded: () {
                                  // Refresh ad details when a review is added
                                  _loadAdDetails(forceRefresh: true);
                                },
                              ),
                            ).then((_) {
                              // Also refresh when the bottom sheet is closed
                              // in case a review was added
                              _loadAdDetails(forceRefresh: true);
                            });
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Star rating row
                              Row(
                                children: [
                                  ...List.generate(5, (index) {
                                    final rating = _currentAd?.rating ?? 0.0;
                                    return Icon(
                                      index < rating ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                      size: 22,
                                    );
                                  }),
                                  const SizedBox(width: 4),
                                  Text(
                                    _currentAd?.rating?.toStringAsFixed(1) ?? '0.0',
                                    style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 14),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              // Reviews count on separate line
                              Text(
                                loc.tapToSeeReviews.replaceAll('{count}', '${_currentAd?.reviewCount ?? 0}'),
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),
                        Text(
                          _currentAd?.createdAt != null 
                              ? loc.publishedAgo.replaceAll('{time}', _formatDate(_currentAd!.createdAt!, loc))
                              : loc.recentlyPublished,
                          style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 12),
                        ),
                        
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),

                  // Right-side Icons Column (Constrained)
                  SizedBox(
                    width: 60, // Prevent it from expanding too much
                    child: Column(
                      children: [
                        Consumer<FavoritesService>(
                          builder: (context, favoritesService, child) {
                            final isFavorite = _currentAd != null 
                                ? favoritesService.isFavorite(_currentAd!.id)
                                : false;
                            
                            return IconButton(
                              icon: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border, 
                                color: Colors.red, 
                                size: 20
                              ),
                              onPressed: _currentAd != null ? _toggleFavorite : null,
                            );
                          },
                        ),
                        Text(loc.translate('favorite'), style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color)),

                        const SizedBox(height: 6),
                        IconButton(
                          icon: Icon(Icons.share, color: theme.iconTheme.color, size: 20),
                          onPressed: () {
                            _shareAd();
                          },
                        ),
                        Text(loc.translate('share'), style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color)),

                        const SizedBox(height: 6),
                        IconButton(
                          icon: Icon(Icons.chat_bubble, color: theme.iconTheme.color, size: 20),
                          onPressed: () {
                            _startChatWithSeller();
                          },
                        ),
                        Text(loc.traderChat, style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color)),
                      ],
                    ),
                  ),
                ],
              ),
            ),


            // Product Information Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? theme.colorScheme.surfaceContainerHighest : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.productInformation,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.titleMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInfoRow(
                                theme,
                                '${loc.platformLabel}:',
                                _currentAd?.platformObj?['name'] ?? _currentAd?.platform ?? 'Unknown',
                                _getPlatformIconUrl(_currentAd),
                              ),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                theme,
                                '${loc.translate('condition')}:',
                                _currentAd?.status ?? 'N/A',
                                null,
                              ),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                theme,
                                '${loc.availability}:',
                                loc.translate('in_stock'),
                                null,
                                valueColor: Colors.green,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInfoRow(
                                theme,
                                '${loc.categoryLabel}:',
                                _currentAd?.categoryObj?['name'] ?? _currentAd?.category ?? 'Unknown',
                                _getCategoryIconUrl(_currentAd),
                              ),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                theme,
                                '${loc.type}:',
                                _currentAd?.status ?? 'N/A',
                                null,
                              ),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                theme,
                                '${loc.location}:',
                                _currentAd?.location ?? 'N/A',
                                null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description Section in Container
            if (_currentAd?.description != null && _currentAd!.description!.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? theme.colorScheme.surfaceContainerHighest : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.description,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleMedium?.color,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _currentAd!.description!,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textTheme.bodyMedium?.color,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 100),
          ],
        ),
                ),
      ),

      // Bottom Buy Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black54 : Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Price Info

            Row(
              mainAxisSize: MainAxisSize.min,
              //crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(width: 10,),
                    Text(
                      '${loc.price} ',
                      style: TextStyle(
                        color: theme.textTheme.bodyLarge?.color?.withOpacity(0.7),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 5,),
                     Text(
                      '${_currentAd?.price ?? 0} ${_currentAd?.currency ?? 'SAR'}',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

              ],
            ),
            // Cart + Buy Button
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.shopping_cart, color: theme.colorScheme.primary),
                  onPressed: _addToCart,
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFF65F6F), Color(0xFFF78164)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _buyNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      loc.buy,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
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
  }

  String? _getCategoryIconUrl(Ad? ad) {
    if (ad == null) return null;
    final icon = ad.categoryObj?['icon'];
    if (icon != null && icon.toString().isNotEmpty) {
      return '${ApiConfig.BASE_URL}/uploads/categories/${icon}';
    }
    return null;
  }

  String? _getPlatformIconUrl(Ad? ad) {
    if (ad == null) return null;
    final icon = ad.platformObj?['icon'];
    if (icon != null && icon.toString().isNotEmpty) {
      return '${ApiConfig.BASE_URL}/uploads/platforms/${icon}';
    }
    return null;
  }

  Widget _buildInfoRow(ThemeData theme, String label, String value, String? iconUrl, {Color? valueColor}) {
    final labelColor = theme.textTheme.bodyMedium?.color?.withOpacity(0.7);
    final valueColorResolved = valueColor ?? theme.textTheme.bodyLarge?.color;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: labelColor,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconUrl != null && iconUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: CachedNetworkImage(
                  imageUrl: iconUrl,
                  width: 16,
                  height: 16,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => SizedBox.shrink(),
                ),
              ),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: valueColorResolved,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _shareAd() async {
    if (_currentAd == null) return;
    
    try {
      final String shareText = '''
Check out this amazing ${_currentAd!.title}!

${_currentAd!.description}

Platform: ${_currentAd!.platform}
Price: ${_currentAd!.price.toStringAsFixed(0)} ${_currentAd!.currency}
Seller: ${_currentAd!.sellerName ?? _currentAd!.seller?.name ?? 'Unknown Seller'}

Available on Gaming App!
''';

      // For now, we'll copy to clipboard and show a message
      // In a real app, you'd use share_plus package
      await Clipboard.setData(ClipboardData(text: shareText));
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.adDetailsCopied),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.failedToShare}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _startChatWithSeller() async {
    if (_currentAd == null) return;
    
    try {
      // Check if user is authenticated
      final authService = Provider.of<AuthService>(context, listen: false);
      if (!authService.isAuthenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.pleaseLogInToChat),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pushNamed(context, '/signin');
        return;
      }

      final sellerId = _currentAd!.sellerId ?? _currentAd!.seller?.id;
      final sellerName = _currentAd!.sellerName ?? _currentAd!.seller?.name ?? AppLocalizations.of(context)!.storeName;
      
      if (sellerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.unableToFindSeller),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Don't allow chatting with yourself
      final currentUser = authService.currentUser;
      if (currentUser != null && currentUser.id == sellerId) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cannotChatWithYourself),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Create or get existing chat
      final chatService = Provider.of<ChatService>(context, listen: false);
      
      // Show loading bar only (clean UI)
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => MediaQuery(
          data: MediaQuery.of(dialogContext).copyWith(
            // Prevent huge/unexpected scaling in dialogs
            textScaler: const TextScaler.linear(1.0),
          ),
          child: Dialog(
            backgroundColor: Theme.of(dialogContext).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: SizedBox(
                width: 260,
                child: LinearProgressIndicator(
                  minHeight: 4,
                  backgroundColor: Color(0xFFF2F2F2),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF65F6F)),
                ),
              ),
            ),
          ),
        ),
      );

      try {
        final chat = await chatService.createOrGetChat(otherPartyId: sellerId, adId: _currentAd!.id);
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog
        }
        
        // Navigate to chat screen
        Navigator.pushNamed(
          context, 
          '/chat',
          arguments: {
            'chatId': chat.id,
            'otherPartyName': sellerName,
            'otherPartyId': sellerId,
            'adId': _currentAd!.id,
            'adTitle': _currentAd!.title,
          },
        );
      } catch (e) {
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.failedToStartChat}: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.error}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

/// Full-screen gallery with pinch-zoom per image and correct [PageController] disposal.
class _ProductImageGallery extends StatefulWidget {
  final List<String> urls;
  final int initialIndex;

  const _ProductImageGallery({
    required this.urls,
    required this.initialIndex,
  });

  @override
  State<_ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<_ProductImageGallery> {
  late final PageController _pageController;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${_index + 1} / ${widget.urls.length}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _index = i),
        itemCount: widget.urls.length,
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 0.5,
            maxScale: 5,
            boundaryMargin: const EdgeInsets.all(80),
            child: Center(
              child: CachedNetworkImage(
                imageUrl: widget.urls[index],
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(color: Colors.white54, strokeWidth: 2),
                ),
                errorWidget: (context, url, error) => Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 64,
                  semanticLabel: 'Image unavailable',
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
