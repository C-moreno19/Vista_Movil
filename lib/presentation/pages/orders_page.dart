import 'package:flutter/material.dart';
import 'dart:convert';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/orders_service.dart';
import '../routes/app_routes.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  int _selectedFilter =
      0; // 0: Todos, 1: En proceso, 2: Entregados, 3: Pendientes

  List<Map<String, dynamic>> _orders = [];
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _loadUserAndOrders();
  }

  Future<void> _loadUserAndOrders() async {
    final user = await AuthService.getCurrentUser();
    if (user == null) {
      setState(() {
        _userEmail = null;
        _orders = [];
      });
      return;
    }
    final email = user['email'] as String?;
    if (email == null) {
      setState(() {
        _userEmail = null;
        _orders = [];
      });
      return;
    }
    final orders = await OrdersService.getOrdersForUser(email);
    setState(() {
      _userEmail = email;
      _orders = orders;
    });
  }

  List<Map<String, dynamic>> get _filteredOrders {
    if (_selectedFilter == 0) return _orders;
    final key = _selectedFilter == 1
        ? 'En proceso'
        : _selectedFilter == 2
            ? 'Entregado'
            : 'Pendiente de pago';
    return _orders.where((o) => o['status'] == key).toList();
  }

  String _formatPrice(int price) {
    return '\$${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Mis Pedidos',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          // Filters as chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _filterChip(0, 'Todos'),
                _filterChip(1, 'En proceso'),
                _filterChip(2, 'Entregados'),
                _filterChip(3, 'Pend.'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _userEmail == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                              'Debes iniciar sesión para ver tus pedidos.'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/login'),
                            child: const Text('Ir a iniciar sesión'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = _filteredOrders[index];
                      return _orderCard(order);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: null,
    );
  }

  Widget _filterChip(int index, String label) {
    final selected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.white : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? AppColors.primary : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : Colors.grey.shade600,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _orderCard(Map<String, dynamic> order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildOrderImage(order['image']),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(order['status'],
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    SizedBox(
                      width: 90,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.textPrimary,
                          side: BorderSide(color: Colors.grey.shade300),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.orderDetail,
                            arguments: order,
                          );
                        },
                        child: const Text('Ver Detalles',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Total: ${_formatPrice(order['total'])}',
                    style: TextStyle(color: Colors.grey.shade700)),
                const SizedBox(height: 4),
                Text('Orden ${order['order']} · ${order['date']}',
                    style:
                        TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderImage(dynamic imageValue) {
    final placeholder =
        Container(color: Colors.grey.shade200, width: 56.0, height: 56.0);

    try {
      if (imageValue == null) return placeholder;

      // String cases
      if (imageValue is String) {
        final s = imageValue;
        if (s.isEmpty) return placeholder;
        if (s.startsWith('assets')) {
          return Image.asset(s,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => placeholder);
        }

        if (s.startsWith('http') || s.startsWith('https')) {
          return Image.network(
            s,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => placeholder,
          );
        }

        // data url (data:image/png;base64,....)
        if (s.startsWith('data:image')) {
          final parts = s.split(',');
          if (parts.length > 1) {
            final base64Str = parts.sublist(1).join(',');
            try {
              final bytes = base64Decode(base64Str);
              return Image.memory(bytes,
                  width: 56, height: 56, fit: BoxFit.cover);
            } catch (_) {
              return placeholder;
            }
          }
        }

        // Try treat as raw base64
        try {
          final bytes = base64Decode(s);
          return Image.memory(bytes, width: 56, height: 56, fit: BoxFit.cover);
        } catch (_) {
          return placeholder;
        }
      }

      // Map cases: { 'url': '...', 'base64': '...' }
      if (imageValue is Map) {
        if (imageValue['url'] is String) {
          final url = imageValue['url'] as String;
          return Image.network(url,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => placeholder);
        }
        if (imageValue['base64'] is String) {
          try {
            final bytes = base64Decode(imageValue['base64'] as String);
            return Image.memory(bytes,
                width: 56, height: 56, fit: BoxFit.cover);
          } catch (_) {
            return placeholder;
          }
        }
      }
    } catch (_) {
      return placeholder;
    }

    return placeholder;
  }
}
