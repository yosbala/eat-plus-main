import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/models/user.dart';
import 'package:eat_plus/screens/profile/contactus_page.dart';
import 'package:eat_plus/screens/profile/help_and_support_page.dart';
import 'package:eat_plus/screens/profile/language_selection_page.dart';
import 'package:eat_plus/screens/home/order_history_page.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  final VoidCallback onLogout;
  final User user;

  const ProfilePage({Key? key, required this.onLogout, required this.user})
    : super(key: key);

  Future<User> _loadUser() async {
    var mobile = user.mobile;
    if(mobile == null || mobile.isEmpty ){
    return  await ApiService().getCustomerByEmailAndSaveToPrefs(user.email!);
    }else{
     return await ApiService().getCustomerByMobileAndSaveToPrefs(user.mobile!);

    }
  }

  @override
  Widget build(BuildContext context) {
    final mockUser = user;
    var l10n = AppLocalizations.of(context)!;

    // Colors matching your Order screens
    const Color primaryOrange = Color(0xFFE65100);
    const Color lightGray = Color(0xFFF5F5F5);
    const Color borderColor = Color(0xFFEEEEEE);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
        //   onPressed: () => Navigator.of(context).pop(),
        // ),
        title: Text(
          l10n.profile,
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<User>(
        future: _loadUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text("Failed to load profile"));
          }

          final mockUser = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Profile Header Card
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: primaryOrange.withOpacity(0.2),
                        child: Icon(
                          Icons.person,
                          size: 36,
                          color: primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mockUser.firstName ?? l10n.user,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mockUser.mobile ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Image.asset(
                            'assets/images/brand_logo.png',
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: onLogout,
                            child: Text(
                              l10n.logout,
                              style: TextStyle(
                                color: primaryOrange,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Menu Items - Modern Cards
                _buildMenuCard(
                  context,
                  icon: Icons.credit_card_outlined,
                  title: l10n.myOrdersBilling,
                  subtitle: l10n.myOrdersBillingSub,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OrderHistoryPage(user: mockUser),
                      ),
                    );
                  },
                ),
                // _buildMenuCard(
                //   context,
                //   icon: Icons.shopping_cart_outlined,
                //   title: l10n.cart,
                //   onTap: () {
                //     Navigator.of(
                //       context,
                //     ).push(MaterialPageRoute(builder: (_) => CartPage(mockUser)));
                //   },
                // ),
                _buildMenuCard(
                  context,
                  icon: Icons.language, //launch the change language page
                  title: l10n.language,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LanguageSelectionPage(),
                      ),
                    );
                  },
                ),
                // _buildMenuCard(
                //   context,
                //   icon: Icons.description_outlined,
                //   title: l10n.termsConditions,
                // ),
                _buildMenuCard(
                  context,
                  icon: Icons.help_outline,
                  title: l10n.helpSupport,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => HelpAndSupportPage(
                          personId: mockUser.personId ?? 0,
                        ), //
                      ),
                    );
                  },
                ),
                _buildMenuCard(
                  context,
                  icon: Icons.location_on_outlined,
                  title: l10n.contactUs,
                  onTap: () {
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => ContactUsPage()));
                  },
                ),

                // _buildMenuCard(
                //   context,
                //   icon: Icons.star_border,
                //   title: l10n.rateUs,
                // ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    String subtitle = '',
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFFE65100), size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        subtitle: subtitle.isNotEmpty
            ? Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              )
            : null,
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
