import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:finanzas_app/models/category.dart';
import 'package:finanzas_app/models/payment_method.dart';
import 'package:finanzas_app/models/transaction.dart';
import 'package:finanzas_app/repositories/transaction_repository.dart';
import 'package:finanzas_app/providers/category_provider.dart';
import 'package:finanzas_app/providers/payment_method_provider.dart';
import 'package:finanzas_app/utils/date_formatter.dart';
import 'package:finanzas_app/utils/selection_bottom_sheet.dart';

// Formatter personalizado para moneda que no interfiere con el borrado
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Permitir borrado completo sin restricciones
    if (newValue.text.isEmpty) {
      return newValue;
    }
    
    // Si se está borrando (el nuevo texto es más corto), permitir el borrado
    if (newValue.text.length < oldValue.text.length) {
      return newValue;
    }
    
    // Solo formatear si se está agregando texto y son solo dígitos
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0));
    }
    
    // Solo aplicar formato si no contiene ya símbolos de moneda
    if (!newValue.text.contains('\$')) {
      double value = double.parse(digitsOnly);
      NumberFormat formatter = NumberFormat.currency(
        locale: 'es_CO',
        symbol: '\$ ',
        decimalDigits: 0,
      );
      String formatted = formatter.format(value).replaceAll(',', '.');
      
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    
    return newValue;
  }
}

class TransactionFormScreen extends ConsumerStatefulWidget {
  final Transaction? transaction; // Para editar transacciones existentes
  
  const TransactionFormScreen({
    super.key,
    this.transaction,
  });

  @override
  ConsumerState<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _scrollController = ScrollController();
  
  // FocusNodes para navegación entre campos
  final _montoFocusNode = FocusNode();
  final _descripcionFocusNode = FocusNode();
  final _fechaFocusNode = FocusNode();
  final _categoriaFocusNode = FocusNode();
  final _medioFocusNode = FocusNode();
  
  DateTime _fechaSeleccionada = DateTime.now();
  Category? _categoriaSeleccionada;
  PaymentMethod? _medioSeleccionado;
  final String _tipoSeleccionado = 'Egreso'; // Valor por defecto
  bool _isLoading = false;

  // Formateo de montos (Pesos Colombianos)
  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$ ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    
    // Si estamos editando, cargar datos existentes
    if (widget.transaction != null) {
      final transaction = widget.transaction!;
      _montoController.text = _formatCurrency(transaction.monto);
      _descripcionController.text = transaction.descripcion;
      _fechaSeleccionada = transaction.fecha;
      
      // Las categorías y medios se cargarán con el provider
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadTransactionData(transaction);
      });
    }
  }

  Future<void> _loadTransactionData(Transaction transaction) async {
    // Cargar categoría y medio de pago desde las relaciones
    // Las categorías ya se cargan por el repository
    // await transaction.category.load();
    // Los métodos de pago ya se cargan por el repository
    // await transaction.paymentMethod.load();
    
    setState(() {
      _categoriaSeleccionada = transaction.category;
      _medioSeleccionado = transaction.paymentMethod;
    });
  }

  String _formatCurrency(double amount) {
    return _currencyFormatter.format(amount).replaceAll(',', '.');
  }

  double _parseCurrency(String text) {
    // Remover símbolos y convertir puntos a números
    String cleanText = text.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanText.isEmpty) return 0.0;
    return double.parse(cleanText);
  }

  void _formatMontoInput(String value) {
    // No formatear en tiempo real para evitar interferencias
    // Solo validar que sean números al escribir
  }

  void _scrollToField(double offset) {
    // Añadir un pequeño delay para asegurar que el teclado se haya mostrado
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          offset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _selectFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      // Usar la localización configurada en MaterialApp
    );

    if (picked != null && picked != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = picked;
      });
    }
  }

  Future<void> _guardarTransaccion() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoriaSeleccionada == null || _medioSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una categoría y medio de pago'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final monto = _parseCurrency(_montoController.text);
      
      if (widget.transaction != null) {
        // Actualizar transacción existente
        await TransactionRepository.update(Transaction(
          id: widget.transaction!.id,
          concepto: _descripcionController.text.trim(),
          monto: monto,
          fecha: _fechaSeleccionada,
          categoryId: _categoriaSeleccionada!.id!,
          paymentMethodId: _medioSeleccionado!.id!,
          tipo: _tipoSeleccionado,
        ));
      } else {
        // Crear nueva transacción
        await TransactionRepository.create(Transaction(
          concepto: _descripcionController.text.trim(),
          monto: monto,
          fecha: _fechaSeleccionada,
          categoryId: _categoriaSeleccionada!.id!,
          paymentMethodId: _medioSeleccionado!.id!,
          tipo: _tipoSeleccionado,
        ));
      }

      if (mounted) {
        Navigator.of(context).pop(true); // Indicar éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.transaction != null 
                ? 'Transacción actualizada exitosamente' 
                : 'Transacción guardada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final paymentMethodsAsync = ref.watch(activePaymentMethodsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction != null 
            ? 'Editar Gasto' 
            : 'Nuevo Gasto'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          top: 16.0,
          bottom: MediaQuery.of(context).viewInsets.bottom + 
                  MediaQuery.of(context).viewPadding.bottom + 16.0,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Campo de Monto
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monto',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _montoController,
                        focusNode: _montoFocusNode,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: '\$ 0',
                          border: OutlineInputBorder(),
                          prefixText: '',
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d\$\s\.]')),
                        ],
                        onTap: () => _scrollToField(0),
                        onFieldSubmitted: (_) {
                          // Formatear y navegar a fecha
                          String text = _montoController.text;
                          if (text.isNotEmpty && !text.startsWith('\$')) {
                            double amount = _parseCurrency(text);
                            if (amount > 0) {
                              _montoController.text = _formatCurrency(amount);
                            }
                          }
                          _fechaFocusNode.requestFocus();
                        },
                        onChanged: (value) {
                          // Permitir entrada libre sin formateo automático
                        },
                        onEditingComplete: () {
                          // Formatear solo cuando termina de editar
                          String text = _montoController.text;
                          if (text.isNotEmpty && !text.startsWith('\$')) {
                            double amount = _parseCurrency(text);
                            if (amount > 0) {
                              _montoController.text = _formatCurrency(amount);
                            }
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'El monto es requerido';
                          }
                          double monto = _parseCurrency(value);
                          if (monto <= 0) {
                            return 'El monto debe ser mayor a 0';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),

              // Fecha
              Focus(
                focusNode: _fechaFocusNode,
                onKeyEvent: (node, event) {
                  if (event is KeyDownEvent && event.logicalKey.keyLabel == 'Enter') {
                    _selectFecha();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: Card(
                  elevation: 2,
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Fecha'),
                    subtitle: Text(
                      DateFormatter.formatLong(_fechaSeleccionada),
                    ),
                    onTap: () {
                      _selectFecha().then((_) => _categoriaFocusNode.requestFocus());
                    },
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Categoría
              Focus(
                focusNode: _categoriaFocusNode,
                child: Card(
                  elevation: 2,
                  child: categoriesAsync.when(
                    data: (categories) => ListTile(
                      leading: _categoriaSeleccionada != null
                          ? Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Color(int.parse(_categoriaSeleccionada!.color.replaceAll('#', '0xFF'))),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text(
                                  _categoriaSeleccionada!.icono,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                            )
                          : const Icon(Icons.category),
                      title: const Text('Categoría'),
                      subtitle: Text(_categoriaSeleccionada?.nombre ?? 'Selecciona una categoría'),
                      onTap: () => _showCategorySelector(categories).then((_) => _medioFocusNode.requestFocus()),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    ),
                    loading: () => const ListTile(
                      leading: Icon(Icons.category),
                      title: Text('Categoría'),
                      subtitle: Text('Cargando...'),
                      trailing: CircularProgressIndicator(),
                    ),
                    error: (error, stack) => ListTile(
                      leading: const Icon(Icons.error),
                      title: const Text('Error'),
                      subtitle: Text('No se pudieron cargar las categorías: $error'),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Medio de Pago
              Focus(
                focusNode: _medioFocusNode,
                child: Card(
                  elevation: 2,
                  child: paymentMethodsAsync.when(
                    data: (paymentMethods) => ListTile(
                      leading: const Icon(Icons.payment),
                      title: const Text('Medio de Pago'),
                      subtitle: Text(_medioSeleccionado?.nombre ?? 'Selecciona un medio de pago'),
                      onTap: () => _showPaymentMethodSelector(paymentMethods).then((_) => _descripcionFocusNode.requestFocus()),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    ),
                    loading: () => const ListTile(
                      leading: Icon(Icons.payment),
                      title: Text('Medio de Pago'),
                      subtitle: Text('Cargando...'),
                      trailing: CircularProgressIndicator(),
                    ),
                    error: (error, stack) => ListTile(
                      leading: const Icon(Icons.error),
                      title: const Text('Error'),
                      subtitle: Text('No se pudieron cargar los medios de pago: $error'),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Descripción
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Descripción',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descripcionController,
                        focusNode: _descripcionFocusNode,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: 'Agrega una descripción (opcional)',
                          border: OutlineInputBorder(),
                        ),
                        onTap: () => _scrollToField(300),
                        onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'La descripción es requerida';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Botón Guardar
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _guardarTransaccion,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Guardando...'),
                          ],
                        )
                      : Text(
                          widget.transaction != null ? 'Actualizar Gasto' : 'Guardar Gasto',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              
              // Espacio adicional para asegurar que todo el contenido sea visible
              const SizedBox(height: 20),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Future<void> _showCategorySelector(List<Category> categories) async {
    final selectedCategory = await context.showSelectionModal<Category>(
      title: 'Seleccionar Categoría',
      items: categories,
      selectedItem: _categoriaSeleccionada,
      itemBuilder: (category) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Color(int.parse(category.color.replaceAll('#', '0xFF'))),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              category.icono,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
        title: Text(
          category.nombre,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Activa',
          style: TextStyle(
            fontSize: 12,
            color: Colors.green[600],
          ),
        ),
      ),
    );
    
    if (selectedCategory != null) {
      setState(() {
        _categoriaSeleccionada = selectedCategory;
      });
    }
  }

  Future<void> _showPaymentMethodSelector(List<PaymentMethod> paymentMethods) async {
    final selectedPaymentMethod = await context.showSelectionModal<PaymentMethod>(
      title: 'Seleccionar Medio de Pago',
      items: paymentMethods,
      selectedItem: _medioSeleccionado,
      itemBuilder: (method) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.payment,
            color: Theme.of(context).primaryColor,
            size: 24,
          ),
        ),
        title: Text(
          method.nombre,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Activo',
          style: TextStyle(
            fontSize: 12,
            color: Colors.green[600],
          ),
        ),
      ),
    );
    
    if (selectedPaymentMethod != null) {
      setState(() {
        _medioSeleccionado = selectedPaymentMethod;
      });
    }
  }

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    _scrollController.dispose();
    _montoFocusNode.dispose();
    _descripcionFocusNode.dispose();
    _fechaFocusNode.dispose();
    _categoriaFocusNode.dispose();
    _medioFocusNode.dispose();
    super.dispose();
  }
}