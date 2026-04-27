import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/NavBar.dart';
import 'package:gaming_app/RouteClass.dart';
import '../../services/ad_service.dart';
import '../../models/ad_model.dart';
import '../../l10n/app_localizations.dart';
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gaming Marketplace',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: MyAdsPage(),
      onGenerateRoute: RouteClass.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyAdsPage extends StatefulWidget {
  const MyAdsPage({super.key});

  @override
  State<MyAdsPage> createState() => _MyAdsPageState();
}

class _MyAdsPageState extends State<MyAdsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedTab = 0; // 0 for Active, 1 for Inactive
  int _selectedStatusTab = 0; // 0 for Canceled, 1 for In progress, 2 for Sold
  bool _isLoading = true;
  List<Ad> _myAds = [];

  @override
  void initState() {
    super.initState();
    _loadMyAds();
  }

  Future<void> _loadMyAds() async {
    try {
      setState(() => _isLoading = true);
      
      final adService = Provider.of<AdService>(context, listen: false);
      
      // Load user's own ads
      _myAds = await adService.getUserAds();
      
      if (mounted) {
        setState(() => _isLoading = false);
      }
      
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.failedToLoadAds}: $e')),
        );
      }
    }
  }

  Future<void> _deleteAd(String adId) async {
    try {
      final adService = Provider.of<AdService>(context, listen: false);
      await adService.deleteAd(adId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.adDeletedSuccessfully)),
        );
        await _loadMyAds(); // Reload ads
      }
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.failedToDeleteAd}: $e')),
        );
      }
    }
  }

  Widget _buildActiveAdsContent() {
    final loc = AppLocalizations.of(context)!;
    final activeAds = _myAds.where((ad) => ad.status != 'sold' && ad.status != 'cancelled').toList();
    
    if (activeAds.isEmpty) {
      return _buildEmptyState(loc.noActiveAds, loc.noActiveAdsMessage);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: activeAds.length,
      itemBuilder: (context, index) {
        return _buildAdCard(activeAds[index]);
      },
    );
  }

  Widget _buildInactiveAdsContent() {
    final loc = AppLocalizations.of(context)!;
    final inactiveAds = _myAds.where((ad) => ad.status == 'sold' || ad.status == 'cancelled').toList();
    
    if (inactiveAds.isEmpty) {
      return _buildEmptyState(loc.noInactiveAds, loc.noInactiveAdsMessage);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _buildStatusTab(loc.cancelled, 0),
              _buildStatusTab(loc.sold, 1),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: inactiveAds.length,
            itemBuilder: (context, index) {
              final ad = inactiveAds[index];
              if (_selectedStatusTab == 0 && ad.status != 'cancelled') return SizedBox.shrink();
              if (_selectedStatusTab == 1 && ad.status != 'sold') return SizedBox.shrink();
              return _buildAdCard(ad);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusTab(String title, int index) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedStatusTab = index),
        child: Container(
          margin: EdgeInsets.only(right: index == 0 ? 10 : 0),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _selectedStatusTab == index ? theme.colorScheme.primary : theme.dividerColor.withOpacity(0.5),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: _selectedStatusTab == index ? theme.colorScheme.onPrimary : theme.textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String message) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sports_esports_outlined,
            size: 80,
            color: theme.iconTheme.color?.withOpacity(0.6),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.iconTheme.color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAdCard(Ad ad) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    ad.sellerName != null && ad.sellerName!.isNotEmpty ? ad.sellerName![0].toUpperCase() : 'U',
                    style: TextStyle(color: theme.colorScheme.onPrimary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ad.sellerName ?? loc.unknownUser,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _formatDate(ad.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.iconTheme.color,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    switch (value) {
                      case 'edit':
                        Navigator.of(context).pushNamed('/editAd', arguments: ad);
                        break;
                      case 'delete':
                        _showDeleteConfirmation(ad.id);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20, color: theme.iconTheme.color),
                          const SizedBox(width: 10),
                          Text(loc.edit),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: theme.colorScheme.error),
                          const SizedBox(width: 10),
                          Text(loc.delete, style: TextStyle(color: theme.colorScheme.error)),
                        ],
                      ),
                    ),
                  ],
                  icon: Icon(Icons.more_vert, color: theme.iconTheme.color),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ad.images.isNotEmpty
                      ? Image.network(
                          ad.images.first,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImagePlaceholder();
                          },
                        )
                      : _buildImagePlaceholder(),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ad.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${ad.categoryName ?? loc.unknown} - ${ad.platformName ?? loc.unknown}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.iconTheme.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '${loc.price}: ',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.iconTheme.color,
                            ),
                          ),
                          Text(
                            '\$${ad.price.toStringAsFixed(2)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(ad.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusText(ad.status),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          if (ad.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.description,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ad.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.sports_esports,
        color: theme.colorScheme.onPrimary,
        size: 40,
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'sold':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String? status) {
    final loc = AppLocalizations.of(context)!;
    switch (status?.toLowerCase()) {
      case 'active':
        return loc.active;
      case 'pending':
        return loc.pending;
      case 'sold':
        return loc.sold;
      case 'cancelled':
        return loc.cancelled;
      default:
        return status?.toUpperCase() ?? loc.unknown;
    }
  }

  String _formatDate(DateTime? date) {
    final loc = AppLocalizations.of(context)!;
    if (date == null) return loc.unknown;
    
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return loc.timeDaysAgo(difference.inDays.toString());
    } else if (difference.inHours > 0) {
      return loc.timeHoursAgo(difference.inHours.toString());
    } else if (difference.inMinutes > 0) {
      return loc.timeMinutesAgo(difference.inMinutes.toString());
    } else {
      return loc.justNow;
    }
  }

  void _showDeleteConfirmation(String adId) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(loc.deleteAd),
        content: Text(loc.deleteAdConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAd(adId);
            },
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            child: Text(loc.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer:  NavBar(currentRoute: 'ads'),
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
          loc.myAds,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.iconTheme.color,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              color: theme.dividerColor.withOpacity(0.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: _selectedTab == 0
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                      ),
                      child: Center(
                        child: Text(
                          loc.active,
                          style: TextStyle(
                            color: _selectedTab == 0 ? theme.colorScheme.onPrimary : theme.textTheme.bodyLarge?.color,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 1),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: _selectedTab == 1
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                      ),
                      child: Center(
                        child: Text(
                          loc.inactive,
                          style: TextStyle(
                            color: _selectedTab == 1 ? theme.colorScheme.onPrimary : theme.textTheme.bodyLarge?.color,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          if (_selectedTab == 0) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pushNamed('/newAd');
                },
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add,
                        color: theme.colorScheme.onPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Text(
                      loc.postANewAd,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
          Expanded(
            child: _isLoading 
              ? Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                  ),
                )
              : _selectedTab == 0 
                ? _buildActiveAdsContent()
                : _buildInactiveAdsContent(),
          ),
        ],
      ),
    );
  }
}