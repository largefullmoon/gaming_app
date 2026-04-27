import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/pages/user/action.dart';
import '../../services/ad_service.dart';
import '../../models/category_model.dart' as CategoryModel;
import '../../models/platform_model.dart' as PlatformModel;
import '../../utils/widgets.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({Key? key}) : super(key: key);

  @override
  _CategoriesPageState createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  bool _isLoading = true;
  List<CategoryModel.Category> _categories = [];
  List<PlatformModel.Platform> _platforms = [];

  @override
  void initState() {
    super.initState();
    _loadCategoriesAndPlatforms();
  }

  Future<void> _loadCategoriesAndPlatforms() async {
    try {
      setState(() => _isLoading = true);
      
      final adService = Provider.of<AdService>(context, listen: false);
      
      final results = await Future.wait([
        adService.getCategories(),
        adService.getPlatforms(),
      ]);
      
      _categories = results[0] as List<CategoryModel.Category>;
      _platforms = results[1] as List<PlatformModel.Platform>;
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load categories: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  void showGameFilterBottomSheet(BuildContext context) {
    bool isDarkMode = false;
    // State variables for selections
    bool isPsSelected = true;
    bool isXboxSelected = false;
    bool isPcLaptopSelected = false;
    bool isNintendoSwitchSelected = false;
    bool isActionSelected = false;
    bool isSportSelected = true;
    bool isFightSelected = false;
    bool isStrategySelected = false;
    bool isShooterSelected = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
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
            mainAxisSize: MainAxisSize.min,
            children: [
              // Platforms Section
              Text(
                'Platforms',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 20),

              // Platform Options
              _buildFilterOption('Ps', isPsSelected, (value) {
                setState(() {
                  isPsSelected = value;
                });
              }),
              const SizedBox(height: 12),

              _buildFilterOption('Xbox', isXboxSelected, (value) {
                setState(() {
                  isXboxSelected = value;
                });
              }),
              const SizedBox(height: 12),

              _buildFilterOption('Pc/Laptop', isPcLaptopSelected, (value) {
                setState(() {
                  isPcLaptopSelected = value;
                });
              }),
              const SizedBox(height: 12),

              _buildFilterOption('Nintendo switch', isNintendoSwitchSelected, (value) {
                setState(() {
                  isNintendoSwitchSelected = value;
                });
              }),

              const SizedBox(height: 32),

              // Categories Section
              Text(
                'Categories',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 20),

              // Category Options
              _buildFilterOption('Action', isActionSelected, (value) {
                setState(() {
                  isActionSelected = value;
                });
              }),
              const SizedBox(height: 12),

              _buildFilterOption('Sport', isSportSelected, (value) {
                setState(() {
                  isSportSelected = value;
                });
              }),
              const SizedBox(height: 12),

              _buildFilterOption('Fight', isFightSelected, (value) {
                setState(() {
                  isFightSelected = value;
                });
              }),
              const SizedBox(height: 12),

              _buildFilterOption('Strategy', isStrategySelected, (value) {
                setState(() {
                  isStrategySelected = value;
                });
              }),
              const SizedBox(height: 12),

              _buildFilterOption('shooter', isShooterSelected, (value) {
                setState(() {
                  isShooterSelected = value;
                });
              }),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(String title, bool isSelected, Function(bool) onChanged) {
    bool isDarkMode = false;
    return GestureDetector(
      onTap: () => onChanged(!isSelected),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.transparent,
                border: Border.all(
                  color: isSelected ? Colors.blue : (isDarkMode ? Colors.grey[600]! : Colors.grey.shade400),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: isSelected
                  ? const Icon(
                Icons.remove,
                color: Colors.white,
                size: 16,
              )
                  : null,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                color: isDarkMode ? Colors.white : Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Categories',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [

                  Expanded(
                    child: TextField(

                      decoration: InputDecoration(
                        hintText: 'Search a game or Platform',

                        prefixIcon: Icon(
                            Icons.search,

                        ),
                        suffixIcon: GestureDetector(
                          onTap: () => showGameFilterBottomSheet(context),
                          child: Icon(
                              Icons.tune,

                          ),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 32),

            // Platforms section
            const Text(
              'Platforms',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 16),

            if (_isLoading)
              const LoadingWidget()
            else if (_platforms.isNotEmpty)
              _buildPlatformsSection()
            else
              _buildDefaultPlatformsSection(),

            const SizedBox(height: 32),

            // Categories section
            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 16),

            if (_isLoading)
              const LoadingWidget()
            else if (_categories.isNotEmpty)
              _buildCategoriesGrid()
            else
              _buildDefaultCategoriesSection(),

          ],
        ),
      ),
    );
  }

  Widget _buildPlatformsSection() {
    // Organize platforms in rows of 2
    List<Widget> rows = [];
    for (int i = 0; i < _platforms.length; i += 2) {
      List<Widget> rowChildren = [];
      
      // Add first platform
      rowChildren.add(
        Expanded(
          child: GestureDetector(
            onTap: () => _navigateToPlatform(_platforms[i]),
            child: _buildPlatformCard(
              _platforms[i].name,
              _getPlatformImagePath(_platforms[i].name),
              _getPlatformColor(_platforms[i].name),
            ),
          ),
        ),
      );
      
      // Add spacing
      rowChildren.add(const SizedBox(width: 12));
      
      // Add second platform if exists
      if (i + 1 < _platforms.length) {
        rowChildren.add(
          Expanded(
            child: GestureDetector(
              onTap: () => _navigateToPlatform(_platforms[i + 1]),
              child: _buildPlatformCard(
                _platforms[i + 1].name,
                _getPlatformImagePath(_platforms[i + 1].name),
                _getPlatformColor(_platforms[i + 1].name),
              ),
            ),
          ),
        );
      } else {
        rowChildren.add(const Expanded(child: SizedBox()));
      }
      
      rows.add(Row(children: rowChildren));
      if (i + 2 < _platforms.length) rows.add(const SizedBox(height: 12));
    }
    
    return Column(children: rows);
  }

  Widget _buildDefaultPlatformsSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildPlatformCard(
                'Playstation',
                'assets/images/pt1.png',
                Colors.blue[900]!,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPlatformCard(
                'X Box-series',
                'assets/images/pt2.png',
                Colors.green[800]!,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildPlatformCard(
                'PC-Laptop',
                'assets/images/ct3.png',
                Colors.grey[700]!,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPlatformCard(
                'Nintendo',
                'assets/images/pt4.png',
                Colors.red[600]!,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoriesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        return _buildGameCard(
          category.name,
          _getCategoryImagePath(category.name),
          _getCategoryColor(category.name),
          () => _navigateToCategory(category),
        );
      },
    );
  }

  Widget _buildDefaultCategoriesSection() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: [
        _buildGameCard('Action', 'assets/images/ct1.png', Colors.orange[600]!, () {
          Navigator.of(context).pushNamed('/action');
        }),
        _buildGameCard('Sports', 'assets/images/ct2.png', Colors.blue[600]!, () {
          _navigateToActionPage('Sports');
        }),
        _buildGameCard('Shooter', 'assets/images/royalguard.png', Colors.red[600]!, () {
          _navigateToActionPage('Shooter');
        }),
        _buildGameCard('Strategy', 'assets/images/king.png', Colors.purple[600]!, () {
          _navigateToActionPage('Strategy');
        }),
        _buildGameCard('Battle Royale', 'assets/images/soldier.png', Colors.green[700]!, () {
          _navigateToActionPage('Battle Royale');
        }),
        _buildGameCard('Fighting', 'assets/images/boxing.png', Colors.red[700]!, () {
          _navigateToActionPage('Fighting');
        }),
        _buildGameCard('Adventure', 'assets/images/boxing.png', Colors.amber[700]!, () {
          _navigateToActionPage('Adventure');
        }),
        _buildGameCard('Survival', 'assets/images/boxing.png', Colors.teal[600]!, () {
          _navigateToActionPage('Survival');
        }),
      ],
    );
  }

  String _getPlatformImagePath(String platformName) {
    switch (platformName.toLowerCase()) {
      case 'playstation':
      case 'ps4':
      case 'ps5':
        return 'assets/images/pt1.png';
      case 'xbox':
      case 'xbox series':
        return 'assets/images/pt2.png';
      case 'pc':
      case 'laptop':
      case 'windows':
        return 'assets/images/ct3.png';
      case 'nintendo':
      case 'switch':
        return 'assets/images/pt4.png';
      default:
        return 'assets/images/pt1.png';
    }
  }

  Color _getPlatformColor(String platformName) {
    switch (platformName.toLowerCase()) {
      case 'playstation':
      case 'ps4':
      case 'ps5':
        return Colors.blue[900]!;
      case 'xbox':
      case 'xbox series':
        return Colors.green[800]!;
      case 'pc':
      case 'laptop':
      case 'windows':
        return Colors.grey[700]!;
      case 'nintendo':
      case 'switch':
        return Colors.red[600]!;
      default:
        return Colors.blue[600]!;
    }
  }

  String _getCategoryImagePath(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'action':
        return 'assets/images/ct1.png';
      case 'sports':
        return 'assets/images/ct2.png';
      case 'shooter':
        return 'assets/images/royalguard.png';
      case 'strategy':
        return 'assets/images/king.png';
      case 'battle royale':
        return 'assets/images/soldier.png';
      case 'fighting':
        return 'assets/images/boxing.png';
      case 'adventure':
        return 'assets/images/boxing.png';
      case 'survival':
        return 'assets/images/boxing.png';
      default:
        return 'assets/images/ct1.png';
    }
  }

  Color _getCategoryColor(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'action':
        return Colors.orange[600]!;
      case 'sports':
        return Colors.blue[600]!;
      case 'shooter':
        return Colors.red[600]!;
      case 'strategy':
        return Colors.purple[600]!;
      case 'battle royale':
        return Colors.green[700]!;
      case 'fighting':
        return Colors.red[700]!;
      case 'adventure':
        return Colors.amber[700]!;
      case 'survival':
        return Colors.teal[600]!;
      default:
        return Colors.blue[600]!;
    }
  }

  void _navigateToCategory(CategoryModel.Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActionPage(
          categoryFilter: category.name,
          title: category.name,
        ),
      ),
    );
  }

  void _navigateToPlatform(PlatformModel.Platform platform) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActionPage(
          platformFilter: platform.name,
          title: platform.name,
        ),
      ),
    );
  }

  void _navigateToActionPage(String filter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActionPage(
          categoryFilter: filter,
          title: filter,
        ),
      ),
    );
  }
  Widget _buildPlatformCard(String title, String imagePath, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Container(
            width: 40,
            height: 40,
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.devices,
                  color: accentColor,
                  size: 30,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(String title, String imagePath, Color accentColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            Container(
              width: 40,
              height: 40,
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }

}

// Usage example:
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gaming Categories',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      home: const CategoriesPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() {
  runApp(MyApp());
}