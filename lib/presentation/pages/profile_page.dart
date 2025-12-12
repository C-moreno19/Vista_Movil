import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/nice_dialog.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    AuthService.getCurrentUser().then((u) {
      setState(() {
        _user = u;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = _user != null ? (_user!['name'] as String) : 'Invitado';
    final email = _user != null ? (_user!['email'] as String) : '';

    String initials() {
      if (_user == null) return 'US';
      final parts = (name).split(' ');
      if (parts.isEmpty) return 'US';
      final a = parts.first.isNotEmpty ? parts.first[0] : '';
      final b = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';
      return (a + b).toUpperCase();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Mi Perfil',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.textPrimary),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Información del usuario
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: AppColors.white,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      initials(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Opciones de menú
            _buildMenuSection(
              'MIS COMPRAS',
              [
                _buildMenuItem(
                  context,
                  Icons.shopping_bag_outlined,
                  'Mis Pedidos',
                  'Ver historial de compras',
                  () {
                    Navigator.pushNamed(context, AppRoutes.orders);
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.favorite_outline,
                  'Mis Favoritos',
                  'Tus productos guardados',
                  () {
                    Navigator.pushNamed(context, AppRoutes.favorites);
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.local_shipping_outlined,
                  'Seguimiento de Envíos',
                  'Rastrea tus paquetes',
                  () {
                    Navigator.pushNamed(context, AppRoutes.shipments);
                  },
                ),
              ],
            ),
            _buildMenuSection(
              'CONFIGURACIÓN',
              [
                _buildMenuItem(
                  context,
                  Icons.location_on_outlined,
                  'Direcciones',
                  'Gestiona tus direcciones',
                  () {
                    Navigator.pushNamed(context, AppRoutes.addresses);
                  },
                ),
                // Métodos de Pago eliminado según solicitud del usuario
                _buildMenuItem(
                  context,
                  Icons.notifications_outlined,
                  'Notificaciones',
                  'Preferencias de notificaciones',
                  () {
                    Navigator.pushNamed(context, AppRoutes.notifications);
                  },
                ),
              ],
            ),
            _buildMenuSection(
              'INFORMACIÓN',
              [
                _buildMenuItem(
                  context,
                  Icons.help_outline,
                  'Ayuda y Soporte',
                  'Preguntas frecuentes',
                  () {
                    Navigator.pushNamed(context, AppRoutes.support);
                  },
                ),
                _buildMenuItem(
                  context,
                  Icons.privacy_tip_outlined,
                  'Términos y Condiciones',
                  'Políticas de privacidad',
                  () {
                    Navigator.pushNamed(context, AppRoutes.terms);
                  },
                ),
              ],
            ),
            _buildMenuSection(
              'CUENTA',
              [
                _buildMenuItem(
                  context,
                  Icons.logout,
                  'Cerrar Sesión',
                  '',
                  () async {
                    final confirmed = await NiceDialog.showConfirm(
                      context,
                      title: 'Cerrar Sesión',
                      content: '¿Estás seguro que deseas cerrar sesión?',
                      cancelText: 'Cancelar',
                      confirmText: 'Cerrar Sesión',
                    );
                    if (confirmed == true) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.login,
                        (route) => false,
                      );
                    }
                  },
                  isDestructive: true,
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          color: AppColors.white,
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : AppColors.textPrimary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDestructive ? Colors.red : AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: isDestructive ? Colors.red : Colors.grey.shade400,
      ),
      onTap: onTap,
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 4,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, AppRoutes.categories);
              break;
            case 1:
              Navigator.pushNamed(context, AppRoutes.search);
              break;
            case 2:
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (route) => false,
              );
              break;
            case 3:
              Navigator.pushNamed(context, AppRoutes.cart);
              break;
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view),
            label: 'Categorías',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Búsqueda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag),
            label: 'Bolsa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
