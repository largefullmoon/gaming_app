import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/ad_service.dart';
import '../../models/ad_model.dart';
import 'storeItemDetail.dart';

class StoreAllProductsPage extends StatefulWidget {
  final String sellerId;
  final String sellerName;
  final String sectionTitle;

  const StoreAllProductsPage({
    Key? key, 
    required this.sellerId,
    required this.sellerName,
    required this.sectionTitle,
  }) : super(key: key);

  @override
  _StoreAllProductsPageState createState() => _StoreAllProductsPageState();
}

class _StoreAllProductsPageState extends State<StoreAllProductsPage> {
  bool _isLoading = true;
  List<Ad> _allProducts = [];
  int _currentPage = 1;
  bool _hasMoreData = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _hasMoreData) {
        _loadMoreProducts();
      }
    }
  }

  Future<void> _loadProducts() async {
    try {
      setState(() => _isLoading = true);
      
      final adService = Provider.of<AdService>(context, listen: false);
      print('Loading products for seller: ${widget.sellerId}');
      
      final result = await adService.getAdsBySeller(
        sellerId: widget.sellerId,
        page: 1,
        limit: 20,
      );
      
      print('Loaded ${result.data.length} products for seller ${widget.sellerId}');
      
      setState(() {
        _allProducts = result.data;
        _currentPage = 1;
        _hasMoreData = result.data.length >= 20;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading products: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load products: $e')),
      );
    }
  }

  Future<void> _loadMoreProducts() async {
    try {
      setState(() => _isLoading = true);
      
      final adService = Provider.of<AdService>(context, listen: false);
      final result = await adService.getAdsBySeller(
        sellerId: widget.sellerId,
        page: _currentPage + 1,
        limit: 20,
      );
      
      setState(() {
        _allProducts.addAll(result.data);
        _currentPage++;
        _hasMoreData = result.data.length >= 20;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('${widget.sectionTitle}'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading && _allProducts.isEmpty
        ? Center(child: CircularProgressIndicator())
        : _allProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No products found',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store info header
                Container(
                  padding: EdgeInsets.all(16),
                  color: Colors.white,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.grey[200],
                        child: Icon(Icons.store, color: Colors.grey[600]),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.sellerName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_allProducts.length} products',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Products grid
                Expanded(
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _allProducts.length + (_hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= _allProducts.length) {
                        return Center(child: CircularProgressIndicator());
                      }
                      
                      final ad = _allProducts[index];
                      return _buildProductCard(ad);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildProductCard(Ad ad) {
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                  color: Colors.grey[100],
                ),
                child: ad.images != null && ad.images!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(
                        ad.images![0],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.image, size: 40, color: Colors.grey);
                        },
                      ),
                    )
                  : Icon(Icons.image, size: 40, color: Colors.grey),
              ),
            ),
            
            // Product info
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ad.title ?? 'Unknown Product',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      ad.platform ?? 'Unknown Platform',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Spacer(),
                    Row(
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber),
                        Text(
                          ' ${(ad.rating ?? 0.0).toStringAsFixed(1)}',
                          style: TextStyle(fontSize: 12),
                        ),
                        Spacer(),
                        Text(
                          '\$${ad.price?.toStringAsFixed(0) ?? '0'}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}