import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/network/api_service.dart';
import 'package:eat_plus/models/address_data.dart';
import 'package:eat_plus/screens/cart/cart_page.dart';
import 'package:eat_plus/screens/home/essentials_page.dart';
import 'package:eat_plus/screens/map/location_picker_screen.dart';
import 'package:eat_plus/screens/auth/login_screen.dart';
import 'package:eat_plus/screens/home/orders_page.dart';
import 'package:eat_plus/screens/profile/profile_page.dart';
import 'package:eat_plus/utils/SecurePrefs.dart';
import 'package:eat_plus/utils/cart_globals.dart';
import 'package:eat_plus/utils/l10n_extensions.dart';
import 'package:eat_plus/utils/language_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../../models/user.dart';

class BottomNavHome extends StatefulWidget {
  final User? user;
  const BottomNavHome({super.key, this.user});

  @override
  State<BottomNavHome> createState() => _BottomNavHomeState();
}

class _BottomNavHomeState extends State<BottomNavHome> {
  int _currentIndex = 0;
  User? _user;
  bool _loading = true;

  final List<Widget> _pagesStatic = [
    // placeholders replaced later after user loads
    const Center(child: CircularProgressIndicator()),
    Center(child: Text('Orders')),
    Center(child: Text('Settings')),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _user = widget.user;
      _loading = false;
      _refreshUserFromApi(); // JUST IN CASE USE THE LATEST USER OBJECT
    } else {
      _loadSavedUser().then((_) {
        // If still no user after loading, we're in guest mode
        _loading = false;
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _loadSavedUser() async {
    final jsonStr = await SecurePrefs.getString('user');
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final Map<String, dynamic> map = jsonDecode(jsonStr);
        _user = User.fromJson(map);
      } catch (_) {
        _user = null;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  bool get _isAuthenticated => _user != null;

  String _shortenAddress(String fullAddress) {
    final parts = fullAddress.split(', ');
    if (parts.length <= 3) return fullAddress;
    return '${parts[0]}, ${parts[1]}, ${parts[3]}}';
  }

  Future<void> _pickLocation() async {
    if (!_isAuthenticated) {
      _showLoginPrompt(
        title: context.l10n.loginToSelectLocation,
        message: context.l10n.mustLoginBeforeCheckout,
      );
      return;
    }

    final pickedData = await Navigator.push<PickedData>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LocationPickerScreen(user: _user, apiService: ApiService()),
      ),
    );

    if (pickedData != null && _user != null) {
      AddressData addressData = AddressData(
        person_id: _user!.personId,
        address: pickedData.address,
        lattitude: pickedData.latLong.latitude.toString(),
        longitude: pickedData.latLong.longitude.toString(),
      );

      try {
        final apiService = ApiService();

        final success = await apiService.postAdress(addressData);
        if (!success) return;

        final user = _user;
        if (user == null) return;

        final mobile = user.mobile;
        final email = user.email;

        User? updatedUser;

        if (mobile != null && mobile.isNotEmpty) {
          updatedUser = await apiService.getCustomerByMobileAndSaveToPrefs(
            mobile,
          );
        } else if (email != null && email.isNotEmpty) {
          updatedUser = await apiService.getCustomerByEmailAndSaveToPrefs(
            email,
          );
        } else {
          return; // no valid identifier
        }

        setState(() {
          _user = updatedUser;
        });
      } catch (e) {
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.locationUpdateError),
              duration: const Duration(seconds: 2),
            ),
          );
          return;
        }
      }

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.locationUpdated(pickedData.address)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showLoginPrompt({required String title, required String message}) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              child: Text(context.l10n.continueAsBrowse),
              onPressed: () => Navigator.pop(ctx),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: Text(context.l10n.loginNow),
              onPressed: () {
                Navigator.pop(ctx);
                _navigateToLogin();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _navigateToLogin() async {
    final loggedInUser = await Navigator.push<User?>(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );

    if (loggedInUser != null && mounted) {
      setState(() => _user = loggedInUser);
    }
  }

  Future<void> _logout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 10),
              Text(
                context.l10n.confirmLogout,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            context.l10n.logoutMessage,
            style: TextStyle(fontSize: 16),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(context.l10n.cancel),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: Text(context.l10n.logout),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
    if (confirm == true) {
      await ApiService().logout();

      // // await prefs.remove('user');
      // if (mounted) {
      //   Navigator.pushAndRemoveUntil(
      //     context,
      //     MaterialPageRoute(builder: (_) => const LoginScreen()),
      //     (route) => false,
      //   );
      // }
      if (mounted) {
        setState(() => _user = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.logoutSuccess)));
      }
    }
  }

  Future<void> _refreshUserFromApi() async {
    try {
      if (_user == null) return;
      final mobile = _user!.mobile;

      User updatedUser;
      if (mobile == null || mobile.isEmpty) {
        final email = _user!.email;
        if (email == null || email.isEmpty) return;

        updatedUser = await ApiService().getCustomerByEmailAndSaveToPrefs(
          email,
        );
      } else {
        updatedUser = await ApiService().getCustomerByMobileAndSaveToPrefs(
          mobile,
        );
      }
      if (!mounted) return;

      setState(() {
        _user = updatedUser;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LanguageProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = <Widget>[
      OrdersPage(user: _user),
      const EssentialsPage(),
      _isAuthenticated
          ? ProfilePage(user: _user!, onLogout: _logout)
          : _buildGuestProfilePage(),
    ];

    String locationPart;
    if (_isAuthenticated &&
        _user?.address != null &&
        _user!.address!.isNotEmpty) {
      locationPart = _user!.address!;
    } else if (_isAuthenticated) {
      locationPart = context.l10n.noLocationSelected;
    } else {
      locationPart = context.l10n.notLoggedIn;
    }

    return Scaffold(
      appBar: _currentIndex != 2
          ? AppBar(
              title: GestureDetector(
                onTap: _pickLocation,
                child: Row(
                  children: [
                    Icon(
                      _isAuthenticated ? Icons.location_pin : Icons.lock,
                      size: 30,
                      color: Colors.orange,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            locationPart.split(', ').take(1).join(', '),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          if (locationPart.split(', ').length > 1)
                            Text(
                              locationPart.split(', ').skip(1).join(', '),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color.fromARGB(179, 85, 54, 54),
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                //LANGAGE SELECTION
                PopupMenuButton<String>(
                  onSelected: (value) {
                    provider.changeLanguage(Locale(value));
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'en', child: Text('English')),
                    const PopupMenuItem(value: 'ar', child: Text('العربية')),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Center(
                      child: Text(
                        provider.appLocale.languageCode == 'en' ? 'EN' : 'AR',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ValueListenableBuilder<List<SelectedProduct>>(
                    valueListenable: CartGlobals.cart,
                    builder: (context, list, child) {
                      final count = list.length;

                      return Badge(
                        label: Text('$count'),
                        isLabelVisible: count > 0,
                        child: IconButton(
                          icon: const Icon(Icons.shopping_cart),
                          onPressed: () async {
                            final loggedInUser = await Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (_) => CartPage(_user),
                                  ),
                                );
                            if (loggedInUser != null && mounted) {
                              setState(() {
                                _user = loggedInUser;
                              });
                            }
                            _refreshUserFromApi();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            )
          : null,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: context.l10n.food,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.storefront_outlined),
            label: context.l10n.essentials,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: context.l10n.profile,
          ),
        ],
      ),
    );
  }

  /// Guest profile page - shows login CTA
  Widget _buildGuestProfilePage() {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profile)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              context.l10n.noProfile,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _navigateToLogin,
              child: Text(context.l10n.signIn),
            ),
          ],
        ),
      ),
    );
  }
}
