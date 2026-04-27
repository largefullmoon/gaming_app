import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/ad_service.dart';
import '../../services/user_service.dart';
import '../../models/ad_model.dart';
import '../../utils/widgets.dart';
import 'storeItemDetail.dart';
import 'store_all_products.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Games Store',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: GamesStorePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GamesStorePage extends StatefulWidget {
  final String? sellerId;
  final String? sellerName;
  final Map<String, dynamic>? sellerData;

  const GamesStorePage({
    Key? key, 
    this.sellerId, 
    this.sellerName,
    this.sellerData,
  }) : super(key: key);

  @override
  _GamesStorePageState createState() => _GamesStorePageState();
}

class _GamesStorePageState extends State<GamesStorePage> {
  bool _isLoading = true;
  List<Ad> _featuredAds = [];
  List<Ad> _popularAds = [];
  List<Ad> _recentAds = [];
  List<Ad> _storeAds = [];
  List<Ad> _bestSellingAds = [];
  Map<String, dynamic>? _storeInfo;

  @override
  void initState() {
    super.initState();
    _loadStoreData();
  }

  Future<void> _loadStoreData() async {
    try {
      setState(() => _isLoading = true);
      
      final adService = Provider.of<AdService>(context, listen: false);
      final userService = Provider.of<UserService>(context, listen: false);
      
      // Load store info first - Always try to get from backend
      if (widget.sellerId != null) {
        _storeInfo = await userService.getSellerProfile(widget.sellerId!);
      } else if (widget.sellerData != null) {
        // If sellerData is provided, use it but still try to get more data from backend
        _storeInfo = widget.sellerData!;
        // Try to get more complete data if we have any identifier
        final sellerId = widget.sellerData!['id'] ?? widget.sellerData!['sellerId'];
        if (sellerId != null) {
          try {
            final backendData = await userService.getSellerProfile(sellerId);
            _storeInfo = {...widget.sellerData!, ...backendData}; // Merge with backend data taking precedence
          } catch (e) {
            print('Could not fetch additional seller data: $e');
          }
        }
      } else {
        // Last resort: try to get any seller profile from available ads
        try {
          final adsResult = await adService.getAds(page: 1, limit: 10);
          if (adsResult.data.isNotEmpty) {
            final firstAd = adsResult.data.first;
            final sellerId = firstAd.sellerId ?? firstAd.seller?.id;
            if (sellerId != null) {
              _storeInfo = await userService.getSellerProfile(sellerId);
              // Store the sellerId for later use if it wasn't provided initially
              if (widget.sellerId == null) {
                // Cannot modify final widget property, so we'll store it in _storeInfo
                _storeInfo!['id'] = sellerId;
              }
            } else {
              throw Exception('No seller data available');
            }
          } else {
            throw Exception('No ads available to extract seller info');
          }
        } catch (e) {
          print('Could not load any seller data from backend: $e');
          // Only use minimal fallback if absolutely no data is available
          _storeInfo = {
            'name': widget.sellerName ?? 'Store',
            'description': 'Store information not available',
            'rating': 0.0,
            'verified': false,
            'location': 'Location not specified',
            'avatar': null,
          };
        }
      }
      
      // Load different sections of ads
      await Future.wait([
        _loadFeaturedAds(adService),
        _loadPopularAds(adService),
        _loadRecentAds(adService),
        _loadStoreAds(adService),
      ]);
      
    } catch (e) {
      print('Error in _loadStoreData: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load store data: $e'),
          backgroundColor: Colors.red,
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: () => _loadStoreData(),
          ),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadStoreAds(AdService adService) async {
    try {
      String? effectiveSellerId = widget.sellerId;
      
      // If no sellerId provided, try to get one from the store info
      if (effectiveSellerId == null && _storeInfo != null) {
        effectiveSellerId = _storeInfo!['id'];
      }
      
      print('Loading store ads for seller ID: $effectiveSellerId');
      
      if (effectiveSellerId != null) {
        // Load ads from this specific seller only
        final result = await adService.getAdsBySeller(
          sellerId: effectiveSellerId,
          limit: 50, // Get more ads to have better selection
        );
        _storeAds = result.data;
        
        print('Loaded ${_storeAds.length} ads from backend');
        
        // Create best selling ads from store ads sorted by rating
        _bestSellingAds = List<Ad>.from(_storeAds)
          ..sort((a, b) {
            // Sort by rating first, then by views/popularity indicators
            final aRating = a.rating ?? 0.0;
            final bRating = b.rating ?? 0.0;
            if (aRating != bRating) {
              return bRating.compareTo(aRating); // Higher rating first
            }
            // If ratings are equal, sort by creation date (newer first)
            return (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now());
          });
        _bestSellingAds = _bestSellingAds.take(8).toList(); // Top 8 best selling
        
        print('Loaded ${_storeAds.length} ads for seller $effectiveSellerId');
        print('Best selling ads: ${_bestSellingAds.length}');
        
      } else {
        // No seller ID available - don't show any store ads
        print('No seller ID available - cannot load store-specific ads');
        _storeAds = [];
        _bestSellingAds = [];
      }
    } catch (e) {
      print('Error loading store ads: $e');
      _storeAds = [];
      _bestSellingAds = [];
    }
  }

  Future<void> _loadFeaturedAds(AdService adService) async {
    try {
      // If we have a specific seller, get their featured ads, otherwise get general featured
      if (widget.sellerId != null) {
        final result = await adService.getAdsBySeller(
          sellerId: widget.sellerId!,
          limit: 5,
        );
        _featuredAds = result.data.take(5).toList();
      } else {
        final result = await adService.searchAds(
          query: '',
          limit: 5,
        );
        _featuredAds = result.results.take(5).toList();
      }
    } catch (e) {
      print('Error loading featured ads: $e');
      _featuredAds = [];
    }
  }

  Future<void> _loadPopularAds(AdService adService) async {
    try {
      // Get general popular ads for comparison/discovery
      final result = await adService.searchAds(
        query: '',
        limit: 8,
      );
      _popularAds = result.results.skip(5).take(8).toList();
    } catch (e) {
      print('Error loading popular ads: $e');
      _popularAds = [];
    }
  }

  Future<void> _loadRecentAds(AdService adService) async {
    try {
      // Get recent ads from all sellers for discovery
      final result = await adService.getAds(
        page: 1,
        limit: 15,
      );
      _recentAds = result.data.take(15).toList();
    } catch (e) {
      print('Error loading recent ads: $e');
      _recentAds = [];
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // Custom header with neon background
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 450, // Further increased height to accommodate all content
                  child: Column(
                    children: [
                      // First half - Dark background with background image
                      // First half - Dark background with background image
                      Expanded(
                        child: Container(
                          height: 20,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                            ),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Background image
                              Container(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage('assets/images/bgimage.png'), // Replace with your image path
                                    //fit: BoxFit.cover,
                                  ),
                                ),
                              ),

                              // Dark overlay for better text visibility
                              Container(
                                color: Colors.black.withOpacity(0.5),
                              ),

                              // Back arrow
                              Positioned(
                                top: 50,
                                left: 20,
                                child: IconButton(
                                  icon: Icon(Icons.arrow_back, color: Colors.white, size: 24),
                                  onPressed: () {
                                    // Handle back navigation
                                    Navigator.pop(context);
                                  },
                                ),
                              ),



                            ],
                          ),
                        ),
                      ),

                      // Second half - Light background with text and button
                      Container(
                        height: 300, // Fixed height instead of Expanded
                        child: Container(
                          width: double.infinity,
                          color: Color(0xFFF5F5F5),
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 60), // Reduced space for overlapping logo

                              // Store name with verified badge
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    (_storeInfo?['name'] ?? 'STORE').toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  if (_storeInfo?['verified'] == true) ...[
                                    SizedBox(width: 8),
                                    Icon(
                                      Icons.verified,
                                      color: Colors.blue,
                                      size: 20,
                                    ),
                                  ],
                                ],
                              ),

                              SizedBox(height: 8),

                              Text(
                                _storeInfo?['description'] ?? 
                                'We are specialized in selling gaming laptop, and\nequipment, we guarantee the best quality',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                                  SizedBox(width: 4),
                                  Text(
                                    _storeInfo?['location'] ?? 'Riyadh, Saudi Arabia',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 15),

                              // Send message button

                                 ElevatedButton.icon(
                                  onPressed: () async {
                                    final effectiveSellerId = widget.sellerId ?? _storeInfo?['id'];
                                    if (effectiveSellerId != null) {
                                      // Handle send message with dynamic seller ID
                                      await _startChatWithSeller(effectiveSellerId);
                                    } else {
                                      // Generic store message
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Cannot start chat - seller information not available')),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                    padding: EdgeInsets.symmetric(vertical: 16,horizontal: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: Icon(Icons.chat_bubble, size: 18,color:Color(0xFFF65F6F) ,),
                                  label: Text(
                                    'Send a message',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                ),

                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Overlapping logo positioned between the two halves
                Positioned(
                  top: 120, // Adjusted position for the new layout
                  left: 0,
                  right: 0,
                  child: Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 45,
                        backgroundColor: Color(0xFFF65F6F),
                        child: ClipOval(
                          child: _storeInfo?['avatar'] != null && _storeInfo!['avatar']!.isNotEmpty
                              ? (_storeInfo!['avatar']!.startsWith('assets/')
                                  ? Image.asset(
                                      _storeInfo!['avatar']!,
                                      width: 90,
                                      height: 90,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.network(
                                      _storeInfo!['avatar']!,
                                      width: 90,
                                      height: 90,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Image.asset(
                                          'assets/images/mg1.png',
                                          width: 90,
                                          height: 90,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ))
                              : Image.asset(
                                  'assets/images/mg1.png', // Default store logo
                                  width: 90,
                                  height: 90,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Customer Rating section
          SliverToBoxAdapter(
            child: Container(
             // margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left-side image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8), // optional rounded corners
                    child: Image.asset(
                      'assets/images/img_7.png', // replace with your image path
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 16), // spacing between image and text

                  // Right-side Column (text) - Shows current store rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Store Rating',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 24),
                            SizedBox(width: 8),
                            Text(
                              '${_calculateStoreRating().toStringAsFixed(1)}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          _storeAds.isEmpty ? 'No ratings yet' : 'Based on ${_storeAds.length} products',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8), // optional rounded corners
                    child: Image.asset(
                      'assets/images/img_7.png', // replace with your image path
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),

            ),
          ),

          // Best Selling Products section
          SliverToBoxAdapter(
            child: Container(
              //margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Best Selling Products',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          final effectiveSellerId = widget.sellerId ?? _storeInfo?['id'];
                          print('See All clicked - Seller ID: $effectiveSellerId');
                          print('Widget seller ID: ${widget.sellerId}');
                          print('Store info ID: ${_storeInfo?['id']}');
                          
                          if (effectiveSellerId != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StoreAllProductsPage(
                                  sellerId: effectiveSellerId,
                                  sellerName: _storeInfo?['name'] ?? 'Store',
                                  sectionTitle: 'Best Selling Products',
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Cannot show products - seller ID not available')),
                            );
                          }
                        },
                        child: Text(
                          'See all',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _isLoading 
                        ? [
                            _buildLoadingCard(),
                            SizedBox(width: 15),
                            _buildLoadingCard(),
                            SizedBox(width: 15),
                            _buildLoadingCard(),
                          ]
                        : _bestSellingAds.isEmpty
                          ? [
                              Container(
                                width: 200,
                                padding: EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    Icon(Icons.inventory_2_outlined, 
                                         size: 48, 
                                         color: Colors.grey[400]),
                                    SizedBox(height: 10),
                                    Text(
                                      'No products available',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ]
                          : _bestSellingAds.map((ad) => 
                              Padding(
                                padding: EdgeInsets.only(right: 15),
                                child: _buildAdCard(ad, Colors.blue),
                              )
                            ).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Products Of This Store section
          SliverToBoxAdapter(
            child: Container(
             // margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Products Of This Store',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          final effectiveSellerId = widget.sellerId ?? _storeInfo?['id'];
                          print('See All Products clicked - Seller ID: $effectiveSellerId');
                          
                          if (effectiveSellerId != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StoreAllProductsPage(
                                  sellerId: effectiveSellerId,
                                  sellerName: _storeInfo?['name'] ?? 'Store',
                                  sectionTitle: 'All Products',
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Cannot show products - seller ID not available')),
                            );
                          }
                        },
                        child: Text(
                          'See all',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _isLoading
                      ? Row(
                          children: [
                            _buildLoadingCard(),
                            SizedBox(width: 15),
                            _buildLoadingCard(),
                            SizedBox(width: 15),
                            _buildLoadingCard(),
                          ],
                        )
                      : _storeAds.isEmpty
                        ? Container(
                            width: 200,
                            padding: EdgeInsets.all(20),
                            child: Column(
                              children: [
                                Icon(Icons.store_outlined, 
                                     size: 48, 
                                     color: Colors.grey[400]),
                                SizedBox(height: 10),
                                Text(
                                  'No products in this store yet',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : Row(
                            children: _storeAds.take(10).map((ad) => 
                              Padding(
                                padding: EdgeInsets.only(right: 15),
                                child: _buildAdCard(ad, Colors.purple),
                              )
                            ).toList(),
                          ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(height: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(String title,String ImagePath, String platform, double rating, String price, Color bgColor) {
    return Container(
      width: 160,
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 160,
            height: 120,
            decoration: BoxDecoration(
              color: bgColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              children: [

                  Container(
                    width: 150,
                    height: 120,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      ImagePath,
                      width: 150,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),

                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(
                    Icons.favorite_border,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4),
          Text(
            platform,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.star, color: Colors.amber, size: 14),
              SizedBox(width: 4),
              Text(
                rating.toString(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Spacer(),
              Text(
                price,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF65F6F),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdCard(Ad ad, Color bgColor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StoreDetailPage(ad: ad),
          ),
        );
      },
      child: Container(
        width: 160,
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 160,
              height: 120,
              decoration: BoxDecoration(
                color: bgColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                children: [
                  Container(
                    width: 150,
                    height: 120,
                    decoration: BoxDecoration(
                      color: bgColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: ad.images.isNotEmpty
                          ? Image.network(
                              ad.images.first,
                              width: 150,
                              height: 120,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: bgColor.withOpacity(0.3),
                                  child: Icon(
                                    Icons.videogame_asset,
                                    color: bgColor,
                                    size: 40,
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: bgColor.withOpacity(0.3),
                              child: Icon(
                                Icons.videogame_asset,
                                color: bgColor,
                                size: 40,
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(
                      ad.isFavorited == true ? Icons.favorite : Icons.favorite_border,
                      color: ad.isFavorited == true ? Colors.red : Colors.grey[400],
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              ad.title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4),
            Text(
              ad.platform,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber, size: 14),
                SizedBox(width: 4),
                Text(
                  '${ad.seller?.rating?.toStringAsFixed(1) ?? '4.5'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Spacer(),
                Text(
                  '${ad.price.toStringAsFixed(0)} ${ad.currency}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF65F6F),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      width: 160,
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 160,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFF65F6F),
                strokeWidth: 2,
              ),
            ),
          ),
          SizedBox(height: 8),
          Container(
            height: 16,
            width: double.infinity,
            color: Colors.grey.shade200,
          ),
          SizedBox(height: 4),
          Container(
            height: 12,
            width: 80,
            color: Colors.grey.shade200,
          ),
        ],
      ),
    );
  }

  double _calculateStoreRating() {
    if (_storeAds.isEmpty) {
      return _storeInfo?['rating']?.toDouble() ?? 0.0;
    }
    
    // Calculate average rating from store's ads
    final ratingsWithValues = _storeAds
        .where((ad) => ad.rating != null && ad.rating! > 0)
        .map((ad) => ad.rating!)
        .toList();
    
    if (ratingsWithValues.isEmpty) {
      return _storeInfo?['rating']?.toDouble() ?? 0.0;
    }
    
    final avgRating = ratingsWithValues.reduce((a, b) => a + b) / ratingsWithValues.length;
    return avgRating;
  }

  Future<void> _startChatWithSeller(String sellerId) async {
    try {
      // Navigate to chat screen with seller info
      Navigator.pushNamed(
        context, 
        '/chat',
        arguments: {
          'otherPartyName': widget.sellerName ?? _storeInfo?['name'] ?? 'Store Owner',
          'otherPartyId': sellerId,
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error starting chat: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}