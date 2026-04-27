import 'package:flutter/material.dart';
import 'package:gaming_app/NavBar.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';

class AboutUsPage extends StatelessWidget {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
   AboutUsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer:  NavBar(currentRoute: 'about'),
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
          localizations.aboutUs,
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Main content card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(height: 30,),
                    // Logo
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.asset(
                          'assets/images/img_1.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                Icons.sports_esports,
                                size: 60,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Title
                    Text(
                      localizations.translate('good_game') ?? 'Good Game',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.titleLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Description
                    Text(
                      localizations.translate('about_us_description') ?? 'We Are The GG Website, Which Is Under The Ownership Of A Good Game For Electronic Marketing, '
                          'A Saudi Institution With Full Saudi Management. We Specialize In Marketing And Promoting Goods,'
                          ' Products And Information About Others, Whether An Individual, An Institution Or A Company,'
                          'And The Institution Specializes In Everything Related To Electronic Games, Whether It Was Devices, '
                          'Products, Information Or Spare Parts, And That The GG Site Allows The User, Whether An Individual,'
                          ' An Institution Or A Company, To Display His Products By Creating An Advertisement On The Site,'
                          ' And Also Allows The User, Whether An Individual, An Organization Or A Company, '
                          'To Purchase Any Product That Was Advertised Through Users In A Manner That Does Not Contravene'
                          ' The Rules And Policies Of Use Of The Site.',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: theme.textTheme.bodyMedium?.color,
                        letterSpacing: 0.3,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Decorative gaming elements

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }


}