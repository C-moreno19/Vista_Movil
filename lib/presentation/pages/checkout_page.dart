import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/adaptive_image.dart';
import '../routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/orders_service.dart';
import '../../core/services/notifications_service.dart';
import 'addresses_page.dart';
import '../../core/services/cart_service.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import '../../core/widgets/nice_dialog.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _paymentMethod = 'credit_card';
  // ✅ FIX 1: Remover _shippingMethod ya que no se usa
  // String _shippingMethod = 'standard';

  // Payment details used for transferencia
  Map<String, dynamic> _paymentDetails = {
    'method': 'Pago Contra Entrega',
  };

  String? _userEmail;
  String? _firstProductImage;
  Map<String, dynamic>? _shippingAddress;
  final List<String> _documentTypes = ['C.C.', 'C.E.', 'Pasaporte', 'NIT'];
  String _selectedDocumentType = 'C.C.';
  final TextEditingController _documentNumberController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUser();
    // default shipping address (can be changed)
    _shippingAddress = {
      'recipient': 'Isabella Ramírez',
      'address': 'Calle 123 #45-67\nMedellín, Antioquia',
      'type': 'Casa'
    };
  }

  // ✅ FIX 2: Agregar verificación de mounted
  Future<void> _loadUser() async {
    final u = await AuthService.getCurrentUser();
    if (!mounted) return;
    if (u != null) setState(() => _userEmail = u['email'] as String?);

    // Load first product image from cart
    final cartItems = await CartService.getCartItems();
    if (cartItems.isNotEmpty && mounted) {
      setState(() => _firstProductImage = cartItems.first['image'] as String?);
    }
  }

  // ✅ FIX 3: Agregar verificación de mounted
  Future<void> _pickReceipt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );
    if (result == null) return;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) return;
    final base64str = base64Encode(bytes);

    if (!mounted) return;

    setState(() {
      _paymentDetails['receipt_base64'] = base64str;
      _paymentDetails['receipt_name'] = file.name;
    });
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Comprobante seleccionado')));
  }

  String _formatPrice(int price) {
    return '\$${price.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )}';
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
        title: const Text('Checkout',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Show image of first product from cart
            if (_firstProductImage != null)
              Container(
                margin: const EdgeInsets.all(16),
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.grey.shade300, blurRadius: 8)
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AdaptiveImage(
                    src: _firstProductImage ?? '',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            _buildSection(
              'Dirección de Envío',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      _shippingAddress?['recipient'] ??
                          'Nombre del destinatario',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                      _shippingAddress?['address'] ??
                          'Dirección no seleccionada',
                      style: TextStyle(color: Colors.grey.shade700)),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () async {
                      final selected =
                          await Navigator.push<Map<String, dynamic>>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddressesPage(selectMode: true),
                        ),
                      );
                      if (selected != null && mounted) {
                        setState(() {
                          _shippingAddress = {
                            'type':
                                selected['type'] ?? selected['label'] ?? 'Casa',
                            'address': selected['address'] ?? '',
                            'recipient': _shippingAddress?['recipient'] ??
                                'Destinatario',
                          };
                        });
                      }
                    },
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Cambiar dirección'),
                  ),
                  const SizedBox(height: 12),
                  // Document type and number - responsive: switch to column on narrow screens
                  LayoutBuilder(builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    const spacing = 12.0;
                    // If narrow, stack vertically to avoid overflow
                    if (width < 360) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: width,
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              value: _selectedDocumentType,
                              items: _documentTypes
                                  .map((d) => DropdownMenuItem(
                                      value: d, child: Text(d)))
                                  .toList(),
                              onChanged: (v) => setState(() =>
                                  _selectedDocumentType =
                                      v ?? _documentTypes[0]),
                              decoration:
                                  const InputDecoration(labelText: 'Tipo doc'),
                            ),
                          ),
                          const SizedBox(height: spacing),
                          TextFormField(
                            controller: _documentNumberController,
                            decoration: const InputDecoration(
                                labelText: 'Número de documento'),
                            keyboardType: TextInputType.text,
                          ),
                        ],
                      );
                    }

                    // Otherwise show in a row with flexible children
                    return Row(
                      children: [
                        Flexible(
                          flex: 1,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: _selectedDocumentType,
                            items: _documentTypes
                                .map((d) =>
                                    DropdownMenuItem(value: d, child: Text(d)))
                                .toList(),
                            onChanged: (v) => setState(() =>
                                _selectedDocumentType = v ?? _documentTypes[0]),
                            decoration:
                                const InputDecoration(labelText: 'Tipo doc'),
                          ),
                        ),
                        const SizedBox(width: spacing),
                        Flexible(
                          flex: 2,
                          child: TextFormField(
                            controller: _documentNumberController,
                            decoration: const InputDecoration(
                                labelText: 'Número de documento'),
                            keyboardType: TextInputType.text,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            _buildSection(
              'Método de Pago',
              Column(
                children: [
                  // Tab-like options: only 2 payment methods
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        // Option 1: Pago Contra Entrega
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _paymentMethod = 'cash';
                              _paymentDetails = {
                                'method': 'Pago Contra Entrega'
                              };
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                color: _paymentMethod == 'cash'
                                    ? AppColors.primary
                                    : Colors.white,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(11),
                                  bottomLeft: Radius.circular(11),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.local_shipping,
                                      color: _paymentMethod == 'cash'
                                          ? Colors.white
                                          : AppColors.textPrimary),
                                  const SizedBox(height: 6),
                                  Text('Pago Contra Entrega',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: _paymentMethod == 'cash'
                                              ? Colors.white
                                              : AppColors.textPrimary,
                                          fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          color: Colors.grey.shade300,
                        ),
                        // Option 2: Transferencia Bancaria
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _paymentMethod = 'pse';
                              _paymentDetails = {
                                'method': 'Transferencia Bancaria'
                              };
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 12),
                              decoration: BoxDecoration(
                                color: _paymentMethod == 'pse'
                                    ? AppColors.primary
                                    : Colors.white,
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(11),
                                  bottomRight: Radius.circular(11),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.account_balance,
                                      color: _paymentMethod == 'pse'
                                          ? Colors.white
                                          : AppColors.textPrimary),
                                  const SizedBox(height: 6),
                                  Text('Transferencia Bancaria',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: _paymentMethod == 'pse'
                                              ? Colors.white
                                              : AppColors.textPrimary,
                                          fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // If transfer selected, show transfer detail box and upload area
                  if (_paymentMethod == 'pse' ||
                      _paymentMethod == 'bank_transfer' ||
                      _paymentMethod == 'transferencia') ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Datos para Transferencia',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          const Text('Banco: Banco XYZ'),
                          const SizedBox(height: 4),
                          const Text('Tipo de Cuenta: Ahorros'),
                          const SizedBox(height: 4),
                          const Text('Número de Cuenta: 1234567890'),
                          const SizedBox(height: 4),
                          const Text('Titular: Selenne Boutique SAS'),
                          const SizedBox(height: 8),
                          Text('Monto a Transferir: ${_formatPrice(299844)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                  width: 90,
                                  height: 90,
                                  color: Colors.grey.shade100,
                                  child: const Icon(Icons.qr_code,
                                      size: 48, color: Colors.grey)),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: GestureDetector(
                                onTap: () async {
                                  await _pickReceipt();
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(8)),
                                  child: _paymentDetails
                                          .containsKey('receipt_base64')
                                      ? Row(
                                          children: [
                                            SizedBox(
                                                width: 48,
                                                height: 48,
                                                child: Image.memory(
                                                    base64Decode(
                                                        _paymentDetails[
                                                            'receipt_base64']),
                                                    fit: BoxFit.cover)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                                child: Text(_paymentDetails[
                                                        'receipt_name'] ??
                                                    'Comprobante')),
                                          ],
                                        )
                                      : const Text(
                                          'Click para subir comprobante (PNG, JPG, <5MB)'),
                                ),
                              )),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                              padding: const EdgeInsets.all(12),
                              color: const Color(0xFFFFF6E0),
                              child: const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        'Importante: Tu pedido quedará en estado "Pendiente" hasta que el administrador confirme tu pago.'),
                                    SizedBox(height: 4),
                                    Text(
                                        'Recibirás una notificación cuando sea aprobado.')
                                  ]))
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Resumen',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildSummaryRow('Subtotal', _formatPrice(251970)),
                  _buildSummaryRow('Envío', _formatPrice(0)),
                  _buildSummaryRow('IVA', _formatPrice(47874)),
                  const Divider(height: 24),
                  _buildSummaryRow('Total', _formatPrice(299844), isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          // ✅ FIX 4: Reemplazar withOpacity por withValues
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -2))
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28)),
              ),
              onPressed: () async {
                // Confirm dialog before saving
                final confirmed = await NiceDialog.show<bool>(
                  context,
                  title: const Text('Confirmar pedido'),
                  content:
                      const Text('¿Deseas confirmar y guardar este pedido?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Confirmar'),
                    ),
                  ],
                );
                if (confirmed != true) return;

                // Build order and save to local orders for current user if available
                if (_userEmail == null) {
                  // ✅ FIX 5: Verificar mounted antes de usar context
                  if (!mounted) return;
                  // ask to login
                  Navigator.pushNamed(context, AppRoutes.login);
                  return;
                }

                // Validate shipping and document info
                if (_shippingAddress == null) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Selecciona una dirección de envío')));
                  return;
                }

                if ((_documentNumberController.text.trim()).isEmpty) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Ingresa el número de documento')));
                  return;
                }

                // Validar que pago contra entrega solo sea en Medellín
                if (_paymentMethod == 'cash') {
                  final address = _shippingAddress?['address'] ?? '';
                  if (!address.toLowerCase().contains('medellín')) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Pago contra entrega solo disponible en Medellín')));
                    return;
                  }
                }

                // Receipt is required ONLY for transfers
                final isTransfer = _paymentMethod == 'pse' ||
                    _paymentMethod == 'bank_transfer' ||
                    _paymentMethod == 'transferencia';
                if (isTransfer) {
                  final hasReceipt = _paymentDetails
                          .containsKey('receipt_base64') &&
                      (_paymentDetails['receipt_base64'] as String).isNotEmpty;
                  if (!hasReceipt) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Debes subir el comprobante de pago para transferencias')));
                    return;
                  }
                }

                // Load cart items to include in the order
                final cartItems = await CartService.getCartItems();
                if (cartItems.isEmpty) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tu carrito está vacío')));
                  return;
                }

                final totalAmount = cartItems.fold<int>(0, (sum, item) {
                  final price = (item['price'] is int)
                      ? item['price'] as int
                      : int.tryParse('${item['price']}') ?? 0;
                  final qty = (item['quantity'] is int)
                      ? item['quantity'] as int
                      : int.tryParse('${item['quantity']}') ?? 1;
                  return sum + price * qty;
                });

                final order = {
                  'status': isTransfer ? 'Pendiente de pago' : 'En proceso',
                  'total': totalAmount,
                  'order':
                      '#${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                  'date':
                      '${DateTime.now().day} de diciembre de ${DateTime.now().year}',
                  'image':
                      'assets/images/products/vestidos/vestido_largo_verano.png',
                  'items': cartItems,
                  'shipping': {
                    'recipient': _shippingAddress?['recipient'] ?? '',
                    'address': _shippingAddress?['address'] ?? '',
                    'type': _shippingAddress?['type'] ?? '',
                    'document_type': _selectedDocumentType,
                    'document_number': _documentNumberController.text.trim(),
                  },
                  'payment': {
                    ..._paymentDetails,
                    'method': _paymentMethod == 'cash'
                        ? 'Pago Contra Entrega'
                        : (_paymentMethod == 'pse'
                            ? 'Transferencia Bancaria'
                            : _paymentDetails['method']),
                  },
                };

                await OrdersService.addOrderForUser(_userEmail!, order);

                // Agregar notificación de nuevo pedido
                await NotificationsService.addNotification(
                  'Pedido Confirmado',
                  'Tu pedido ${order['order']} ha sido confirmado exitosamente. Será procesado pronto.',
                );

                // Limpiar carrito tras realizar el pedido
                await CartService.clearCart();

                if (!mounted) return;

                // Mostrar la lista de pedidos del usuario
                Navigator.pushNamed(context, AppRoutes.orders);
              },
              child: const Text('Confirmar Pedido',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _documentNumberController.dispose();
    super.dispose();
  }

  Widget _buildSection(String title, Widget content) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: isBold ? 16 : 14,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 18 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ FIX 7: Remover método _buildOptionCard ya que nunca se usa
  // (El método completo se eliminó porque no se referencia en ningún lugar)
}
