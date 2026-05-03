import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/storage/review_purchase_storage.dart';
import 'package:flutter_application_1/core/storage/session_storage.dart';
import 'package:flutter_application_1/core/widgets/app_drawer.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/feature/auth/api/authService.dart';
import 'package:flutter_application_1/feature/auth/presentation/loginScreen.dart';
import 'package:flutter_application_1/feature/favorites/presentation/favorites_screen.dart';
import 'package:flutter_application_1/feature/delivery/api/delivery_addresses_service.dart';
import 'package:flutter_application_1/feature/delivery/data/models/delivery_address_response.dart';
import 'package:flutter_application_1/feature/orders/api/orders_service.dart';
import 'package:flutter_application_1/feature/orders/data/models/order_response.dart';
import 'package:flutter_application_1/feature/profile/api/profile_service.dart';
import 'package:flutter_application_1/feature/profile/data/models/profile_response.dart';
import 'package:flutter_application_1/feature/delivery/presentation/delivery_addresses_screen.dart';
import 'package:flutter_application_1/feature/orders/presentation/orders_list_screen.dart';
import 'package:flutter_application_1/feature/profile/presentation/change_password_screen.dart';
import 'package:flutter_application_1/feature/profile/presentation/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _session = SessionStorage();
  final _authService = AuthService();
  final _profileService = ProfileService();
  final _ordersService = OrdersService();
  final _addressesService = DeliveryAddressesService();

  ProfileResponse? _profile;
  List<OrderResponse>? _ordersSnapshot;
  List<DeliveryAddressResponse>? _addressesSnapshot;
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    final p = await _profileService.getProfile();
    if (!mounted) return;
    if (p == null) {
      setState(() {
        _profile = null;
        _ordersSnapshot = null;
        _addressesSnapshot = null;
        _loading = false;
        _loadFailed = true;
      });
      return;
    }
    final orders = await _ordersService.getAll();
    final addresses = await _addressesService.getAll();
    if (!mounted) return;
    setState(() {
      _profile = p;
      _ordersSnapshot = orders;
      _addressesSnapshot = addresses;
      _loading = false;
      _loadFailed = false;
    });
  }

  Future<void> _logout(BuildContext context) async {
    await _authService.logout();
    await _session.clearToken();
    await ReviewPurchaseStorage.instance.clear();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      LoginScreen.routeName,
      (route) => false,
    );
  }

  String _displayPhone(ProfileResponse p) {
    final t = p.phone.trim();
    return t.isEmpty ? '—' : t;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Builder(
          builder: (scaffoldContext) {
            if (_loading) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFFF7A2D)));
            }
            if (_loadFailed || _profile == null) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Не удалось загрузить профиль',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _loadProfile,
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            }

            final p = _profile!;
            final ordersCount = (_ordersSnapshot ?? const <OrderResponse>[]).length;
            final addressesCount = (_addressesSnapshot ?? const <DeliveryAddressResponse>[]).length;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PizzeriaLogo(fontSize: 22),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
                            icon: const Icon(Icons.menu, color: Color(0xFFFF7A2D), size: 28),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                          ),
                          const SizedBox(height: 4),
                          Material(
                            color: const Color(0xFF8B1538),
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              onTap: () => _logout(context),
                              borderRadius: BorderRadius.circular(10),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                child: Text(
                                  'Выйти',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    p.username.isEmpty ? '—' : p.username,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _displayPhone(p),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _ProfileMenuButton(
                    icon: Icons.add_a_photo_outlined,
                    label: 'Изменить данные пользователя',
                    showChevron: false,
                    onTap: () async {
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(
                            initialUsername: p.username,
                            initialPhone: p.phone,
                            initialEmail: p.email,
                          ),
                        ),
                      );
                      if (ok == true && mounted) _loadProfile();
                    },
                  ),
                  const SizedBox(height: 12),
                  _ProfileMenuButton(
                    icon: Icons.favorite_border,
                    label: 'Избранное',
                    showChevron: true,
                    onTap: () => Navigator.of(context).pushNamed(FavoritesScreen.routeName),
                  ),
                  const SizedBox(height: 12),
                  _ProfileMenuButton(
                    icon: Icons.lock_outline,
                    label: 'Изменить пароль',
                    showChevron: true,
                    onTap: () async {
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
                      );
                      if (ok == true && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Пароль изменён')),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 28),
                  _StatCard(
                    title: 'История заказов:',
                    count: ordersCount,
                    trailing: Icon(
                      Icons.assignment_turned_in_outlined,
                      size: 56,
                      color: Colors.black.withOpacity(0.75),
                    ),
                    onTap: () async {
                      await Navigator.of(context).pushNamed(OrdersListScreen.routeName);
                      if (mounted) _loadProfile();
                    },
                  ),
                  const SizedBox(height: 16),
                  _StatCard(
                    title: 'Адреса доставки:',
                    count: addressesCount,
                    trailing: Icon(
                      Icons.local_shipping_outlined,
                      size: 56,
                      color: Colors.black.withOpacity(0.75),
                    ),
                    onTap: () async {
                      await Navigator.of(context).pushNamed(DeliveryAddressesScreen.routeName);
                      if (mounted) _loadProfile();
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileMenuButton extends StatelessWidget {
  const _ProfileMenuButton({
    required this.icon,
    required this.label,
    required this.showChevron,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 0,
      shadowColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Icon(icon, size: 26, color: Colors.black87),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (showChevron)
                  Icon(Icons.chevron_right, color: Colors.black.withOpacity(0.35), size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.count,
    required this.trailing,
    this.onTap,
  });

  final String title;
  final int count;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final inner = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
        trailing,
      ],
    );

    final box = Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: inner,
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: box,
      ),
    );
  }
}
