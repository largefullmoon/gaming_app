import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gaming_app/NavBar.dart';
import 'package:gaming_app/IconNavBar.dart';
import 'package:gaming_app/pages/user/NewAd.dart';
import 'package:gaming_app/pages/user/NotificationPage.dart';
import 'package:gaming_app/RouteClass.dart';
import 'package:gaming_app/pages/user/action.dart';
import 'package:gaming_app/pages/user/categories.dart';
import 'package:gaming_app/pages/user/storeItemDetail.dart';
import 'package:gaming_app/pages/user/mycart.dart';
import '../../services/auth_service.dart';
import '../../services/ad_service.dart';
import '../../services/user_service.dart';
import '../../services/socket_service.dart';
import '../../services/favorites_service.dart';
import '../../services/cart_service.dart';
import '../../services/chat_service.dart';
import '../../services/language_service.dart';
import '../../services/banner_service.dart' as BannerService;
import '../../models/ad_model.dart';
import '../../utils/widgets.dart';
import '../../utils/helpers.dart';
import '../../config/api_config.dart';
import '../../l10n/app_localizations.dart';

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
      home: HomeScreen(),
      onGenerateRoute: RouteClass.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isDarkMode = false;
  bool showOnlyAds = false;
  bool showFilters = false;
  String? _selectedCategory;
  String? selectedPlatform;
  bool _isLoading = true;
  List<Ad> _featuredAds = [];
  List<Ad> _recentAds = [];
  List<BannerService.AppBanner> _banners = [];
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  // Featured carousel state
  final PageController _featuredPageController = PageController();
  int _currentFeaturedPage = 0;
  
  // Filter state
  Set<String> _selectedPlatformNames = <String>{};
  Set<String> _selectedCategoryNames = <String>{};
  String _currentSearchQuery = '';
  
  /// Home "All ads" list: fixed 10 items per page with bottom bar navigation.
  static const int _adsPerPage = 10;
  int _adsPage = 1;
  int _totalAdPages = 1;
  bool _isLoadingPageTurn = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    // Avoid notifyListeners during widget build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFavorites();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _featuredPageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      setState(() => _isLoading = true);
      
      final adService = Provider.of<AdService>(context, listen: false);
      final userService = Provider.of<UserService>(context, listen: false);
      
      // Load categories, platforms, and banners
      await Future.wait([
        adService.getCategories(),
        adService.getPlatforms(),
      ]);
      
      // Load banners
      final banners = await BannerService.BannerService.getBanners();
      
      // Load featured (first 5 of page 1) and first page of all ads (10 per page)
      final adsResponse = await adService.getAds(page: 1, limit: _adsPerPage);
      
      // Set banners and ads data
      if (mounted) {
        setState(() {
          _banners = banners;
          _adsPage = 1;
          _totalAdPages = adsResponse.totalPages < 1 ? 1 : adsResponse.totalPages;
          if (adsResponse.data.isNotEmpty) {
            _featuredAds = adsResponse.data.take(5).toList();
            _recentAds = adsResponse.data;
            print('Loaded ${_banners.length} banners, ${_featuredAds.length} featured ads and ${_recentAds.length} recent ads (page 1/$_totalAdPages)');
          } else {
            _recentAds = [];
            _featuredAds = [];
            print('Loaded ${_banners.length} banners, no ads from backend');
          }
        });
      }
      
    } catch (e) {
      // Handle error
      print('Failed to load ads: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load data: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadFavorites() async {
    final favoritesService = Provider.of<FavoritesService>(context, listen: false);
    await favoritesService.loadFavorites();
  }

  Future<void> _goToAdsPage(int page) async {
    if (page < 1 || page > _totalAdPages || page == _adsPage || _isLoadingPageTurn) return;

    try {
      setState(() => _isLoadingPageTurn = true);

      final adService = Provider.of<AdService>(context, listen: false);
      final adsResponse = await adService.getAds(page: page, limit: _adsPerPage);

      if (!mounted) return;

      setState(() {
        _adsPage = adsResponse.page;
        _totalAdPages = adsResponse.totalPages < 1 ? 1 : adsResponse.totalPages;
        _recentAds = adsResponse.data;
      });

      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    } catch (e) {
      print('Failed to load ads page: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load page: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingPageTurn = false);
      }
    }
  }

  Widget _buildFixedAdsPaginationBar() {
    if (showOnlyAds || _isLoading) return const SizedBox.shrink();
    if (_recentAds.isEmpty && _totalAdPages <= 1) return const SizedBox.shrink();

    final canPrev = _adsPage > 1 && !_isLoadingPageTurn;
    final canNext = _adsPage < _totalAdPages && !_isLoadingPageTurn;

    return Material(
      elevation: 12,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.first_page),
                tooltip: 'First page',
                onPressed: canPrev ? () => _goToAdsPage(1) : null,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Previous',
                onPressed: canPrev ? () => _goToAdsPage(_adsPage - 1) : null,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _isLoadingPageTurn
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: isDarkMode ? Colors.white : Colors.red,
                        ),
                      )
                    : Text(
                        '$_adsPage / $_totalAdPages',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Next',
                onPressed: canNext ? () => _goToAdsPage(_adsPage + 1) : null,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              IconButton(
                icon: const Icon(Icons.last_page),
                tooltip: 'Last page',
                onPressed: canNext ? () => _goToAdsPage(_totalAdPages) : null,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _performSearch(String query) async {
    _currentSearchQuery = query.trim();
    final adService = Provider.of<AdService>(context, listen: false);
    
    try {
      setState(() => _isLoading = true);
      
      if (_currentSearchQuery.isNotEmpty || _selectedPlatformNames.isNotEmpty || _selectedCategoryNames.isNotEmpty) {
        // Use search endpoint for any query or filter
        await adService.searchAds(
          query: _currentSearchQuery.isEmpty ? '' : _currentSearchQuery, // Allow empty query for filtering
          platform: _selectedPlatformNames.isNotEmpty ? _selectedPlatformNames.first : null,
          category: _selectedCategoryNames.isNotEmpty ? _selectedCategoryNames.first : null,
        );
        
        setState(() {
          showOnlyAds = true; // Show only filtered results
        });
      } else {
        // Load initial data when no search/filter is active
        await _loadInitialData();
        setState(() {
          showOnlyAds = false; // Show full home UI
        });
      }
      
    } catch (e) {
      print('Error searching ads: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error searching: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void toggleDarkMode() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  // Language Selection Dialog – uses LanguageService so app locale updates
  void _showLanguageDialog(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context, listen: false);
    final isDark = isDarkMode;
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? Color(0xFF2A2A2A) : Colors.white,
          title: Text(
            'Select Language',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Container(
                  width: 30,
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Image.asset(
                      'assets/images/saudi_flag.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.green,
                          child: Center(
                            child: Text(
                              'SA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                title: Text(
                  'العربية (Arabic)',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () async {
                  Navigator.of(dialogContext).pop();
                  await languageService.setLanguage(const Locale('ar'));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Language changed to Arabic')),
                    );
                  }
                },
              ),
              ListTile(
                leading: Container(
                  width: 30,
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Image.asset(
                      'assets/images/us_flag.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.blue,
                          child: Center(
                            child: Text(
                              'US',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                title: Text(
                  'English',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () async {
                  Navigator.of(dialogContext).pop();
                  await languageService.setLanguage(const Locale('en'));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Language changed to English')),
                    );
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Filter Bottom Sheet Function
  void showGameFilterBottomSheet(BuildContext context) {
    final adService = Provider.of<AdService>(context, listen: false);
    
    // Initialize with current selections
    Set<String> selectedPlatforms = Set.from(_selectedPlatformNames);
    Set<String> selectedCategories = Set.from(_selectedCategoryNames);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final loc = AppLocalizations.of(context)!;
        return StatefulBuilder(
        builder: (context, setState) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: isDarkMode ? Color(0xFF2A2A2A) : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.filterGames,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedPlatforms.clear();
                            selectedCategories.clear();
                          });
                        },
                        child: Text(
                          loc.translate('clear_all'),
                          style: TextStyle(color: Colors.blue),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Platforms Section
                      Text(
                        loc.platforms,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dynamic Platform Options from API
                      if (adService.platforms.isEmpty)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: adService.platforms.map((platform) {
                            final isSelected = selectedPlatforms.contains(platform.name);
                            return FilterChip(
                              label: Text(platform.name),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    selectedPlatforms.add(platform.name);
                                  } else {
                                    selectedPlatforms.remove(platform.name);
                                  }
                                });
                              },
                              selectedColor: Colors.blue.withOpacity(0.2),
                              checkmarkColor: Colors.blue,
                              backgroundColor: isDarkMode ? Colors.grey[700] : Colors.grey[100],
                              labelStyle: TextStyle(
                                color: isDarkMode 
                                    ? (isSelected ? Colors.blue : Colors.white)
                                    : (isSelected ? Colors.blue : Colors.black),
                              ),
                            );
                          }).toList(),
                        ),

                      const SizedBox(height: 32),

                      // Categories Section
                      Text(
                        loc.categories,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dynamic Category Options from API
                      if (adService.categories.isEmpty)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: adService.categories.map((category) {
                            final isSelected = selectedCategories.contains(category.name);
                            return FilterChip(
                              label: Text(category.name),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    selectedCategories.add(category.name);
                                  } else {
                                    selectedCategories.remove(category.name);
                                  }
                                });
                              },
                              selectedColor: Colors.orange.withOpacity(0.2),
                              checkmarkColor: Colors.orange,
                              backgroundColor: isDarkMode ? Colors.grey[700] : Colors.grey[100],
                              labelStyle: TextStyle(
                                color: isDarkMode 
                                    ? (isSelected ? Colors.orange : Colors.white)
                                    : (isSelected ? Colors.orange : Colors.black),
                              ),
                            );
                          }).toList(),
                        ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // Apply Button at bottom
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(top: 16),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Apply the filters with actual names from API
                    _applySelectedFilters(
                      platformNames: selectedPlatforms.toList(),
                      categoryNames: selectedCategories.toList(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    selectedPlatforms.isEmpty && selectedCategories.isEmpty
                        ? loc.applyFilters
                        : '${loc.applyFilters} (${selectedPlatforms.length + selectedCategories.length})',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      },
    );
  }

  // Apply selected filters
  void _applySelectedFilters({
    required List<String> platformNames,
    required List<String> categoryNames,
  }) {
    // Save current filter selections
    setState(() {
      _selectedPlatformNames = platformNames.toSet();
      _selectedCategoryNames = categoryNames.toSet();
    });
    
    // Apply search/filter with current query and new filters
    _performSearch(_currentSearchQuery.isEmpty ? _searchController.text : _currentSearchQuery);
    
    // Show feedback to user
    String filterText = '';
    if (platformNames.isNotEmpty || categoryNames.isNotEmpty) {
      List<String> appliedFilters = [];
      if (platformNames.isNotEmpty) {
        appliedFilters.add('${platformNames.length} platform(s)');
      }
      if (categoryNames.isNotEmpty) {
        appliedFilters.add('${categoryNames.length} category(s)');
      }
      filterText = 'Filters applied: ${appliedFilters.join(', ')}';
    } else {
      filterText = 'All filters cleared';
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(filterText),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Clear all filters and search
  void _clearAllFilters() {
    setState(() {
      _selectedPlatformNames.clear();
      _selectedCategoryNames.clear();
      _currentSearchQuery = '';
      _searchController.clear();
    });
    
    // Reload initial data
    _loadInitialData();
  }

  // Check if any filters are applied
  bool get _hasActiveFilters => 
      _selectedPlatformNames.isNotEmpty || 
      _selectedCategoryNames.isNotEmpty || 
      _currentSearchQuery.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return WillPopScope(
      onWillPop: () async {
        return false; // Prevent going back to login/signup
      },
      child: Scaffold(
        backgroundColor: isDarkMode ? Color(0xFF121212) : Colors.grey[50],
        drawer: showOnlyAds ? null : NavBar(currentRoute: 'home'),
        bottomNavigationBar: _buildFixedAdsPaginationBar(),
        appBar: AppBar(
          backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          elevation: 0,
          leadingWidth: showOnlyAds ? 60 : 90,
          leading: showOnlyAds 
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
                onPressed: () {
                  setState(() {
                    showOnlyAds = false;
                    _selectedPlatformNames.clear();
                    _selectedCategoryNames.clear();
                    _currentSearchQuery = '';
                    _searchController.clear();
                  });
                  _loadInitialData(); // Reload all data
                },
              )
            : Builder(
                builder: (context) => SizedBox(
                  width: 90,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(width: 5,),
                      IconButton(
                        icon: Icon(
                          Icons.menu,
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                      ),
                      SizedBox(width: 5,),
                      Consumer<LanguageService>(
                        builder: (context, languageService, _) {
                          final langCode = languageService.locale.languageCode.toUpperCase();
                          return GestureDetector(
                            onTap: () => _showLanguageDialog(context),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: isDarkMode ? Colors.grey[700] : Colors.grey[200],
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  langCode,
                                  style: TextStyle(
                                    color: isDarkMode ? Colors.white : Colors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
          title: Text(
            showOnlyAds 
              ? (_selectedCategoryNames.isNotEmpty 
                  ? _selectedCategoryNames.first
                  : _selectedPlatformNames.isNotEmpty 
                    ? _selectedPlatformNames.first
                    : _currentSearchQuery.isNotEmpty
                      ? 'Search Results'
                      : 'Results')
              : 'Home',
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          actions: [
            GestureDetector(
              onTap: toggleDarkMode,
              child: Container(
                margin: EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  backgroundColor: isDarkMode ? Colors.black : Colors.white,
                  radius: 16,
                  child: Icon(
                    isDarkMode ? Icons.light_mode : Icons.dark_mode,
                    color: isDarkMode ? Colors.yellow : Colors.grey[600],
                    size: 18,
                  ),
                ),
              ),
            ),
            // Cart Icon with Badge
            Consumer<CartService>(
              builder: (context, cartService, child) {
                return Container(
                  width: 40,
                  height: 40,
                  margin: EdgeInsets.only(right: 8),
                  child: Center(
                    child: Stack(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.shopping_cart,
                            color: isDarkMode ? Colors.grey[700] : Colors.red,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => MyCartPage()),
                            );
                          },
                        ),
                        if (cartService.totalItems > 0)
                          Positioned(
                            right: 5,
                            top: 5,
                            child: Container(
                              constraints: BoxConstraints(minWidth: 16),
                              height: 16,
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${cartService.totalItems}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Container(
              width: 40,
              height: 40,
              margin: EdgeInsets.only(right: 12),
              child:Center(
                child: Stack(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.notifications,
                        color: isDarkMode ? Colors.grey[700] : Colors.red,
                      ),
                      onPressed: () {
                        Navigator.of(context).pushNamed('/notification');
                      },
                    ),
                    Positioned(
                      right: 5,
                      top: 5,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Search Bar – uses theme so dark/light matches app
              Builder(
                builder: (context) {
                  final theme = Theme.of(context);
                  return Padding(
                    padding: EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.dividerColor.withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                        onSubmitted: (value) {
                          if (value.trim().isNotEmpty) {
                            setState(() {
                              showOnlyAds = true;
                            });
                          }
                          _performSearch(value);
                        },
                        decoration: InputDecoration(
                          hintText: localizations.searchGamePlaceholder,
                          hintStyle: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.hintColor,
                          ),
                          prefixIcon: GestureDetector(
                            onTap: () {
                              if (_searchController.text.trim().isNotEmpty) {
                                setState(() {
                                  showOnlyAds = true;
                                });
                              }
                              _performSearch(_searchController.text);
                            },
                            child: Icon(
                              Icons.search,
                              color: theme.iconTheme.color ?? theme.hintColor,
                            ),
                          ),
                          suffixIcon: GestureDetector(
                            onTap: () => showGameFilterBottomSheet(context),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  Icons.tune,
                                  color: _hasActiveFilters
                                      ? theme.colorScheme.primary
                                      : (theme.iconTheme.color ?? theme.hintColor),
                                ),
                                if (_hasActiveFilters)
                                  Positioned(
                                    right: 4,
                                    top: 4,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.error,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Conditional rendering based on showOnlyAds
              if (!showOnlyAds) ...[
                // Featured Banners Carousel
                Container(
                  height: 180,
                  child: _banners.isEmpty
                      ? PageView(
                          controller: _featuredPageController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentFeaturedPage = index;
                            });
                          },
                          children: [
                            _buildFeaturedCard(
                              'Gaming Deals', 
                              Colors.blue, 
                              'assets/images/gamecrousal/img.png',
                              onTap: () {
                                _searchController.text = 'deals';
                                _performSearch('deals');
                              },
                            ),
                            _buildFeaturedCard(
                              'Top Platforms', 
                              Colors.purple, 
                              'assets/images/gamecrousal/img.png',
                              onTap: () {
                                setState(() {
                                  selectedPlatform = null; // Reset to show all platforms
                                  showFilters = true;
                                });
                              },
                            ),
                            _buildFeaturedCard(
                              'New Arrivals', 
                              Colors.orange, 
                              'assets/images/gamecrousal/img.png',
                              onTap: () {
                                _searchController.text = 'new';
                                _performSearch('new');
                              },
                            ),
                          ],
                        )
                      : PageView.builder(
                          controller: _featuredPageController,
                          itemCount: _banners.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentFeaturedPage = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final banner = _banners[index];
                            return _buildBannerCard(banner);
                          },
                        ),
                ),

                // Page Indicator - Animated
                Center(
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: _buildPageIndicators(),
                    ),
                  ),
                ),

                // Platforms Section
                _buildSectionHeader(context, localizations.platforms),
                Consumer<AdService>(
                  builder: (context, adService, child) {
                    if (adService.platforms.isEmpty) {
                      return Container(
                        height: 120,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return Container(
                      height: 120,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        children: adService.platforms.map((platform) {
                          return Padding(
                            padding: EdgeInsets.only(right: 10),
                            child: _buildPlatformCardWithIcon(
                              platform.name,
                              platform.icon.isNotEmpty 
                                  ? '${ApiConfig.BASE_URL}/uploads/platforms/${platform.icon}'
                                  : null,
                              () {
                                setState(() {
                                  _selectedPlatformNames = {platform.name};
                                  _selectedCategoryNames.clear();
                                  _currentSearchQuery = '';
                                  _searchController.clear();
                                  showOnlyAds = true;
                                });
                                _performSearch('');
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
                SizedBox(height: 10),

                // Categories Section
                _buildSectionHeader(context, localizations.categories),
                Consumer<AdService>(
                  builder: (context, adService, child) {
                    if (adService.categories.isEmpty) {
                      return Container(
                        height: 120,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return Container(
                      height: 120,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        children: adService.categories.map((category) {
                          return Padding(
                            padding: EdgeInsets.only(right: 10),
                            child: _buildCategoryCardWithIcon(
                              category.name,
                              category.icon.isNotEmpty 
                                  ? '${ApiConfig.BASE_URL}/uploads/categories/${category.icon}'
                                  : null,
                              () {
                                setState(() {
                                  _selectedCategoryNames = {category.name};
                                  _selectedPlatformNames.clear();
                                  _currentSearchQuery = '';
                                  _searchController.clear();
                                  showOnlyAds = true;
                                });
                                _performSearch('');
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
                SizedBox(height: 10),
              ],

              // Ads Section with Add Button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localizations.ads,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        if (showOnlyAds) {
                          // Back to home view
                          setState(() {
                            showOnlyAds = false;
                            _selectedPlatformNames.clear();
                            _selectedCategoryNames.clear();
                            _currentSearchQuery = '';
                            _searchController.clear();
                          });
                          _loadInitialData();
                        } else {
                          // Show all ads
                          setState(() {
                            showOnlyAds = true;
                          });
                        }
                      },
                      child: Text(
                        showOnlyAds ? localizations.seeLess : localizations.seeAll,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),

              // Post New Ad Button - only show when not in ads-only mode
              if (!showOnlyAds)
                Container(
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFF65F6F), Color(0xFFF78164)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/newAd');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          localizations.postNewAd,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              SizedBox(height: 20),

              // Game Listings from Backend
              if (_isLoading)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (showOnlyAds)
                Consumer<AdService>(
                  builder: (context, adService, child) {
                    if (adService.ads.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            localizations.noAdsAvailable,
                            style: TextStyle(
                              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    }
                    
                    return Column(
                      children: adService.ads.map((ad) => _buildGameCardFromAd(ad)).toList(),
                    );
                  },
                )
              else
                // Recent ads: one page at a time (10 per page); use bottom bar to change page
                Column(
                  children: [
                    if (_recentAds.isEmpty)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            localizations.noAdsAvailable,
                            style: TextStyle(
                              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ),
                      )
                    else
                      Column(
                        children: _recentAds.map((ad) => _buildGameCardFromAd(ad)).toList(),
                      ),
                  ],
                ),
              SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(String title, Color color, String imagePath, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Colors.black.withOpacity(0.3), Colors.transparent],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 4,
                      color: Colors.black.withOpacity(0.8),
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

  Widget _buildBannerCard(BannerService.AppBanner banner) {
    return GestureDetector(
      onTap: () {
        // Handle banner tap - could navigate to link or perform search
        if (banner.buttonLink.isNotEmpty) {
          if (banner.buttonLink.startsWith('search:')) {
            String searchQuery = banner.buttonLink.replaceFirst('search:', '');
            _searchController.text = searchQuery;
            _performSearch(searchQuery);
          }
          // Add more navigation logic as needed
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16),
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey[200],
        ),
        child: banner.image.isNotEmpty
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: banner.image.startsWith('http') 
                          ? banner.image 
                          : '${ApiConfig.BASE_URL}/uploads/${banner.image}',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) {
                        print('Error loading banner image: $error');
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blue, Colors.purple],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: Icon(Icons.image_not_supported, color: Colors.white, size: 48),
                          ),
                        );
                      },
                    ),
                  ),
                  // Overlay with gradient
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [Colors.black.withOpacity(0.4), Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (banner.title.isNotEmpty)
                              Text(
                                banner.title,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(0, 1),
                                      blurRadius: 4,
                                      color: Colors.black.withOpacity(0.8),
                                    ),
                                  ],
                                ),
                              ),
                            if (banner.subtitle.isNotEmpty)
                              SizedBox(height: 4),
                            if (banner.subtitle.isNotEmpty)
                              Text(
                                banner.subtitle,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(0, 1),
                                      blurRadius: 4,
                                      color: Colors.black.withOpacity(0.8),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Colors.blue, Colors.purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (banner.title.isNotEmpty)
                        Text(
                          banner.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      if (banner.subtitle.isNotEmpty)
                        SizedBox(height: 8),
                      if (banner.subtitle.isNotEmpty)
                        Text(
                          banner.subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16,
                          ),
                        ),
                      if (banner.description.isNotEmpty)
                        SizedBox(height: 8),
                      if (banner.description.isNotEmpty)
                        Text(
                          banner.description,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildFeaturedAdCard(Ad ad) {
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
        margin: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Background image
              Container(
                height: double.infinity,
                width: double.infinity,
                child: ad.images.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: ad.images.first,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[300],
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) {
                          return Image.asset(
                            'assets/images/gamecrousal/img.png',
                            fit: BoxFit.cover,
                          );
                        },
                      )
                    : Image.asset(
                        'assets/images/gamecrousal/img.png',
                        fit: BoxFit.cover,
                      ),
              ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
              // Content overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ad.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 4,
                              color: Colors.black.withOpacity(0.8),
                            ),
                          ],
                        ),
                      ),
                      // Temporary debug info
                      Text(
                        'Images: ${ad.images.length}',
                        style: TextStyle(
                          color: Colors.yellow,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 4,
                              color: Colors.black.withOpacity(0.8),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${ad.price.toStringAsFixed(0)} ${ad.currency}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 4,
                              color: Colors.black.withOpacity(0.8),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final seeAllText = AppLocalizations.of(context)?.seeAll ?? 'See all';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed('/seeAll');
            },
            child: Text(
              seeAllText,
              style: TextStyle(
                fontSize: 14,
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformCard(String name, String imagePath, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        // Navigate to filtered view based on platform
        setState(() {
          _selectedPlatformNames = {name};
          _selectedCategoryNames.clear();
          _currentSearchQuery = '';
          _searchController.clear();
          showOnlyAds = true;
        });
        _performSearch('');
      },
      child: Container(
        width: 180,
        margin: EdgeInsets.only(right: 10, top: 12),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Bottom container with name
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: isDarkMode ? Color(0xFF2A2A2A) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.1),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.grey.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Console image positioned above and to the right
            SizedBox(width: 5),
            Positioned(
              top: 0,
              right: 10,
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          name.toLowerCase().contains('playstation')
                              ? Icons.sports_esports
                              : Icons.videogame_asset,
                          size: 40,
                          color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlatformCardWithIcon(String name, String? iconUrl, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        margin: EdgeInsets.only(right: 10, top: 12),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Bottom container with name
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: isDarkMode ? Color(0xFF2A2A2A) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.1),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.grey.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Icon positioned above and to the right
            Positioned(
              top: 0,
              right: 10,
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: iconUrl != null
                      ? CachedNetworkImage(
                          imageUrl: iconUrl,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => Container(
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) {
                            return Container(
                              decoration: BoxDecoration(
                                color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.videogame_asset,
                                size: 40,
                                color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                              ),
                            );
                          },
                        )
                      : Icon(
                          Icons.videogame_asset,
                          size: 40,
                          color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCardWithIcon(String name, String? iconUrl, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        margin: EdgeInsets.only(right: 10, top: 12),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Bottom container with name
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: isDarkMode ? Color(0xFF2A2A2A) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode
                          ? Colors.black.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.1),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.grey.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Icon positioned above and to the right
            Positioned(
              top: 0,
              right: 10,
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: iconUrl != null
                      ? CachedNetworkImage(
                          imageUrl: iconUrl,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => Container(
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) {
                            return Container(
                              decoration: BoxDecoration(
                                color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.category,
                                size: 40,
                                color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                              ),
                            );
                          },
                        )
                      : Icon(
                          Icons.category,
                          size: 40,
                          color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCardFromAd(Ad ad) {
    return Consumer<FavoritesService>(
      builder: (context, favoritesService, child) {
        final isFavorite = favoritesService.isFavorite(ad.id);
        
        return GestureDetector(
          onTap: () async {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StoreDetailPage(ad: ad),
              ),
            );
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDarkMode ? Color(0xFF2A2A2A) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDarkMode
                      ? Colors.black.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Game Image with Carousel
                Container(
                  width: 60,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ad.images.isNotEmpty && ad.images.length > 1
                        ? PageView.builder(
                            itemCount: ad.images.length,
                            itemBuilder: (context, index) {
                              return CachedNetworkImage(
                                imageUrl: ad.images[index],
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                  child: Center(
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                ),
                                errorWidget: (context, url, error) {
                                  return Container(
                                    color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                    child: Icon(
                                      Icons.videogame_asset,
                                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                    ),
                                  );
                                },
                              );
                            },
                          )
                        : ad.images.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: ad.images.first,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                  child: Center(
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                ),
                                errorWidget: (context, url, error) {
                                  return Container(
                                    color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                    child: Icon(
                                      Icons.videogame_asset,
                                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                    ),
                                  );
                                },
                              )
                            : Container(
                                color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.videogame_asset,
                                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                      size: 16,
                                    ),
                                    Text(
                                      'No Image',
                                      style: TextStyle(
                                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                        fontSize: 6,
                                      ),
                                    ),
                                    Text(
                                      '(${ad.images.length})',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                  ),
                ),
                SizedBox(width: 12),

                // Game Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ad.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () async {
                              // Navigate to chat with seller
                              final sellerId = ad.sellerId ?? ad.seller?.id ?? ad.id;
                              final sellerName = ad.seller?.name ?? ad.sellerName ?? 'Unknown Seller';
                              await _startChatWithSeller(sellerId, sellerName, ad.id);
                            },
                            child: Text(
                              ad.seller?.name ?? ad.sellerName ?? 'Unknown Seller',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          SizedBox(width: 4),
                          if (ad.seller?.verified == true || ad.sellerVerified == true)
                            Icon(Icons.verified, color: Colors.blue, size: 12),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        ad.platform,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.orange, size: 14),
                          SizedBox(width: 2),
                          Text(
                            '${ad.rating?.toStringAsFixed(1) ?? '0.0'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            '(${ad.reviewCount ?? 0})',
                            style: TextStyle(
                              fontSize: 10,
                              color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Price, Chat, and Favorite
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.grey[400],
                      ),
                      onPressed: () async {
                        await favoritesService.toggleFavorite(ad.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isFavorite 
                                  ? 'Removed from favorites' 
                                  : 'Added to favorites'
                            ),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${ad.price.toStringAsFixed(0)} ${ad.currency}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    SizedBox(height: 8),
                    // Chat Button
                    GestureDetector(
                      onTap: () async {
                        final sellerId = ad.sellerId ?? ad.seller?.id ?? ad.id;
                        final sellerName = ad.seller?.name ?? ad.sellerName ?? 'Unknown Seller';
                        await _startChatWithSeller(sellerId, sellerName, ad.id);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_bubble_outline, 
                                size: 14, color: Colors.blue.shade600),
                            SizedBox(width: 4),
                            Text(
                              'Chat',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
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

  Future<void> _startChatWithSeller(String sellerId, String sellerName, String adId) async {
    try {
      // Check if user is authenticated
      final authService = Provider.of<AuthService>(context, listen: false);
      if (!authService.isAuthenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please log in to start a chat'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pushNamed(context, '/signin');
        return;
      }

      // Don't allow chatting with yourself
      final currentUser = authService.currentUser;
      if (currentUser != null && currentUser.id == sellerId) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You cannot chat with yourself'),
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
            backgroundColor: Colors.white,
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
        final chat = await chatService.createOrGetChat(otherPartyId: sellerId, adId: adId);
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
          },
        );
      } catch (e) {
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start chat: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Build animated page indicators
  List<Widget> _buildPageIndicators() {
    List<Widget> indicators = [];
    int totalPages = _banners.isEmpty ? 3 : _banners.length; // 3 default cards or banners count
    
    for (int i = 0; i < totalPages; i++) {
      indicators.add(
        AnimatedContainer(
          duration: Duration(milliseconds: 300),
          width: i == _currentFeaturedPage ? 20 : 8,
          height: 4,
          margin: EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: i == _currentFeaturedPage 
                ? Colors.red 
                : (isDarkMode ? Colors.grey[600] : Colors.grey[300]),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
    }
    
    return indicators;
  }
}
