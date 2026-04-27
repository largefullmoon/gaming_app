import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gaming_app/pages/user/storeItemDetail.dart';
import 'package:gaming_app/NavBar.dart';
import '../../services/favorites_service.dart';
import '../../models/ad_model.dart';
import '../../l10n/app_localizations.dart';


void main() {
  runApp(MyApp());
}

// ignore: use_key_in_widget_constructors
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Favorites',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: FavoritePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FavoritePage extends StatefulWidget {
  @override
  _FavoritePageState createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  bool _isLoading = true;
  List<Ad> _favoriteAds = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _loadFavoriteAds();
  }

  Future<void> _loadFavoriteAds() async {
    try {
      setState(() => _isLoading = true);
      
      print('FavoritePage: Starting to load favorites...');
      
      final favoritesService = Provider.of<FavoritesService>(context, listen: false);
      
      // Load favorites from API
      await favoritesService.loadFavorites();
      
      // Use the favorite ads from the service
      setState(() {
        _favoriteAds = favoritesService.favoriteAds;
      });
      
      print('FavoritePage: Loaded ${_favoriteAds.length} favorites');
      
    } catch (e) {
      print('FavoritePage: Error loading favorites: $e');
      if (mounted) {
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${loc.failedToLoadFavorites}: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: NavBar(currentRoute: 'favorites'),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.iconTheme.color),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          loc.myFavorites,
          style: TextStyle(
            color: theme.textTheme.titleLarge?.color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: theme.colorScheme.primary))
          : _favoriteAds.isEmpty
              ? _buildEmptyState(theme, loc)
              : _buildFavoritesList(theme, loc),
    );
  }

  Widget _buildEmptyState(ThemeData theme, AppLocalizations loc) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 200,
                  height: 200,
                  child: Image.asset(
                    'assets/images/fav.png',
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: 40),
                Text(
                  loc.noItemsInFavorites,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          width: double.infinity,
          margin: EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushNamed('/home');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: Text(
              loc.goToHomePage,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesList(ThemeData theme, AppLocalizations loc) {
    return Consumer<FavoritesService>(
      builder: (context, favoritesService, child) {
        final countText = _favoriteAds.length == 1
            ? loc.favoriteOne
            : loc.favoritesMany.replaceAll('{count}', _favoriteAds.length.toString());
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    countText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: _favoriteAds.length,
                itemBuilder: (context, index) {
                  final ad = _favoriteAds[index];
                  return _buildFavoriteCard(theme, loc, ad, favoritesService);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFavoriteCard(ThemeData theme, AppLocalizations loc, Ad ad, FavoritesService favoritesService) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoreDetailPage(ad: ad),
            ),
          );
        },
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ad.images.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: ad.images.first,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Icon(Icons.image, color: theme.iconTheme.color?.withOpacity(0.5)),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Icon(Icons.broken_image, color: theme.iconTheme.color?.withOpacity(0.5)),
                        ),
                      )
                    : Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.image, color: theme.iconTheme.color?.withOpacity(0.5)),
                      ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    ad.category,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${ad.price} ${ad.currency}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 12, color: theme.iconTheme.color?.withOpacity(0.7)),
                      SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          ad.location ?? loc.locationNotSpecified,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color?.withOpacity(0.8),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.favorite,
                color: theme.colorScheme.primary,
                size: 24,
              ),
              onPressed: () async {
                await favoritesService.toggleFavorite(ad.id);
                _loadFavoriteAds();
              },
            ),
          ],
        ),
      ),
    );
  }
}