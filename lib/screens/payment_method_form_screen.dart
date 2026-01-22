import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finanzas_app/providers/payment_method_provider.dart';
import 'package:finanzas_app/models/payment_method.dart';

class PaymentMethodFormScreen extends ConsumerStatefulWidget {
  final PaymentMethod? paymentMethod; // null = crear nuevo, !null = editar existente
  
  const PaymentMethodFormScreen({super.key, this.paymentMethod});

  @override
  ConsumerState<PaymentMethodFormScreen> createState() => _PaymentMethodFormScreenState();
}

class _PaymentMethodFormScreenState extends ConsumerState<PaymentMethodFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  String _selectedIcon = 'payments';
  bool _isLoading = false;

  // Iconos predefinidos para medios de pago
  final Map<String, IconData> _icons = {
    'payments': Icons.payments,
    'credit_card': Icons.credit_card,
    'swap_horiz': Icons.swap_horiz,
    'account_balance_wallet': Icons.account_balance_wallet,
    'account_balance': Icons.account_balance,
    'money': Icons.money,
    'attach_money': Icons.attach_money,
    'payment': Icons.payment,
    'mobile_friendly': Icons.mobile_friendly,
    'qr_code': Icons.qr_code,
    'contactless': Icons.contactless,
    'savings': Icons.savings,
  };

  @override
  void initState() {
    super.initState();
    
    // Si estamos editando, prellenar campos
    if (widget.paymentMethod != null) {
      _nombreController.text = widget.paymentMethod!.nombre;
      _selectedIcon = widget.paymentMethod!.icono;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.paymentMethod != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Medio de Pago' : 'Nuevo Medio de Pago'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Campo de nombre
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del medio de pago',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                  hintText: 'Ej: Tarjeta de Crédito Visa',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingresa un nombre';
                  }
                  if (value.trim().length < 2) {
                    return 'El nombre debe tener al menos 2 caracteres';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // Selector de icono
              const Text(
                'Ícono',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                height: 200,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: _icons.length,
                  itemBuilder: (context, index) {
                    final iconName = _icons.keys.elementAt(index);
                    final iconData = _icons[iconName]!;
                    final isSelected = iconName == _selectedIcon;
                    
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = iconName),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected 
                            ? Colors.blue.withOpacity(0.2)
                            : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected 
                              ? Colors.blue 
                              : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              iconData,
                              color: isSelected 
                                ? Colors.blue 
                                : Colors.grey[600],
                              size: 28,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              iconName.replaceAll('_', ' '),
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected 
                                  ? Colors.blue 
                                  : Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const Spacer(),
              
              // Vista previa
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _icons[_selectedIcon]!,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Vista previa:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            _nombreController.text.isEmpty 
                              ? 'Nombre del medio de pago' 
                              : _nombreController.text,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Botón de guardar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _savePaymentMethod,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        isEditing ? 'Actualizar Medio de Pago' : 'Crear Medio de Pago',
                        style: const TextStyle(fontSize: 16),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _savePaymentMethod() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final nombre = _nombreController.text.trim();
      
      if (widget.paymentMethod != null) {
        // Editar medio de pago existente
        await ref.read(paymentMethodNotifierProvider.notifier).updatePaymentMethod(
          id: widget.paymentMethod!.id!,
          nombre: nombre,
          icono: _selectedIcon,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medio de pago actualizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Crear nuevo medio de pago
        await ref.read(paymentMethodNotifierProvider.notifier).createPaymentMethod(
          nombre: nombre,
          icono: _selectedIcon,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medio de pago creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
      Navigator.of(context).pop();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}