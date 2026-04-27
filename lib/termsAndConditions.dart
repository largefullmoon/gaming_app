import 'package:flutter/material.dart';
import 'package:gaming_app/NavBar.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';

class TermsAndConditionsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
    
    final List<TermsItem> termsItems = [
      TermsItem(title: localizations.translate('terms_of_use') ?? 'Terms of use'),
      TermsItem(title: localizations.aboutUs),
      TermsItem(title: localizations.termsAndConditions),
      TermsItem(title: localizations.translate('our_responsibility') ?? 'Our Responsibility'),
      TermsItem(title: localizations.translate('user_registration_conditions') ?? 'User registration conditions'),
      TermsItem(title: localizations.translate('prohibited_goods') ?? 'Prohibited goods'),
      TermsItem(title: localizations.translate('security_policy') ?? 'The security policy of (GG)'),
    ];

    void _onItemTap(String title) {
      print('Tapped on: $title');
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: NavBar(
        currentRoute: 'terms',
      ),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.menu,
            color: theme.appBarTheme.foregroundColor,
          ),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          localizations.termsAndConditions,
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        itemCount: termsItems.length,
        separatorBuilder: (context, index) => Divider(
          color: theme.dividerColor,
          thickness: 0.5,
          height: 1,
        ),
        itemBuilder: (context, index) {
          final item = termsItems[index];
          return InkWell(
            onTap: () => _onItemTap(item.title),
            splashColor: theme.splashColor,
            highlightColor: theme.highlightColor,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
                  Icon(
                    isArabic ? Icons.chevron_left : Icons.chevron_right,
                    color: theme.iconTheme.color,
                    size: 24,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class TermsItem {
  final String title;

  TermsItem({required this.title});
}

// Example detail page that you can navigate to
class DetailPage extends StatelessWidget {
  final String title;

  const DetailPage({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            isArabic ? Icons.arrow_forward : Icons.arrow_back,
            color: theme.appBarTheme.foregroundColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.titleLarge?.color,
              ),
            ),
            SizedBox(height: 20),
            Text(
              localizations.translate('terms_content_placeholder') ?? 'This is the content for $title. You can add your specific terms and conditions content here.',
              style: TextStyle(
                fontSize: 16,
                color: theme.textTheme.bodyMedium?.color,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}