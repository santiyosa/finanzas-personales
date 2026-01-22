import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:finanzas_app/models/loan.dart';
import 'package:finanzas_app/repositories/loan_repository.dart';import 'package:finanzas_app/utils/date_formatter.dart';
class LoanFormScreen extends ConsumerStatefulWidget {
  final Loan? loan; // Para editar préstamos existentes
  
  const LoanFormScreen({
    Key? key,
    this.loan,
  }) : super(key: key);

  @override
  ConsumerState<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends ConsumerState<LoanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _nombreDeudorController = TextEditingController();
  final _notasController = TextEditingController();
  
  // FocusNodes para navegación entre campos
  final _montoFocusNode = FocusNode();
  final _nombreDeudorFocusNode = FocusNode();
  final _notasFocusNode = FocusNode();
  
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
    if (widget.loan != null) {
      final loan = widget.loan!;
      _montoController.text = _formatCurrency(loan.monto);
      _nombreDeudorController.text = loan.nombreDeudor;
      _notasController.text = loan.notas ?? '';
    }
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

  Future<void> _guardarPrestamo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final monto = _parseCurrency(_montoController.text);
      
      if (widget.loan != null) {
        // Actualizar préstamo existente
        await LoanRepository.update(Loan(
          id: widget.loan!.id,
          concepto: _nombreDeudorController.text.trim(),
          montoTotal: monto,
          montoRestante: monto,
          tasaInteres: 0.0,
          fechaInicio: DateTime.now(),
          fechaVencimiento: DateTime.now().add(const Duration(days: 30)),
          tipo: 'Préstamo',
          estado: 'pendiente',
          notas: _notasController.text.trim().isNotEmpty 
              ? _notasController.text.trim() 
              : null,
        ));
      } else {
        // Crear nuevo préstamo
        await LoanRepository.create(Loan(
          concepto: _nombreDeudorController.text.trim(),
          montoTotal: monto,
          montoRestante: monto,
          tasaInteres: 0.0,
          fechaInicio: DateTime.now(),
          fechaVencimiento: DateTime.now().add(const Duration(days: 30)),
          tipo: 'Préstamo',
          estado: 'pendiente',
          notas: _notasController.text.trim().isNotEmpty 
              ? _notasController.text.trim() 
              : null,
        ));
      }

      if (mounted) {
        Navigator.of(context).pop(true); // Indicar éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.loan != null 
                ? 'Préstamo actualizado exitosamente' 
                : 'Préstamo registrado exitosamente'),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.loan != null 
            ? 'Editar Préstamo' 
            : 'Nuevo Préstamo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Información del préstamo
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.attach_money,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Información del Préstamo',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Nombre del deudor
                      TextFormField(
                        controller: _nombreDeudorController,
                        focusNode: _nombreDeudorFocusNode,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Deudor',
                          hintText: 'Ej: Juan Pérez',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        textCapitalization: TextCapitalization.words,
                        onFieldSubmitted: (_) => _montoFocusNode.requestFocus(),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'El nombre del deudor es requerido';
                          }
                          if (value.trim().length < 2) {
                            return 'El nombre debe tener al menos 2 caracteres';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),

              // Monto
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Monto del Préstamo',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _montoController,
                        focusNode: _montoFocusNode,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(
                          fontSize: 24, 
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                        decoration: const InputDecoration(
                          hintText: '\$ 0',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.monetization_on),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d\$\s\.]')),
                        ],
                        onFieldSubmitted: (_) => _notasFocusNode.requestFocus(),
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

              // Notas (opcional)
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.note,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Notas Adicionales',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Opcional',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notasController,
                        focusNode: _notasFocusNode,
                        maxLines: 4,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: 'Agrega notas sobre el préstamo (opcional)',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
                      ),
                    ],
                  ),
                ),
              ),

              if (widget.loan == null) ...[
                const SizedBox(height: 16),
                
                // Información sobre la fecha automática
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'La fecha del préstamo se registrará automáticamente como ${DateFormatter.formatShort(DateTime.now())}',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Botón Guardar
              ElevatedButton(
                onPressed: _isLoading ? null : _guardarPrestamo,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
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
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text('Guardando...'),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save),
                          const SizedBox(width: 8),
                          Text(
                            widget.loan != null ? 'Actualizar Préstamo' : 'Registrar Préstamo',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ),

              // Espaciado adicional al final para evitar que el botón se pegue al borde
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _montoController.dispose();
    _nombreDeudorController.dispose();
    _notasController.dispose();
    _montoFocusNode.dispose();
    _nombreDeudorFocusNode.dispose();
    _notasFocusNode.dispose();
    super.dispose();
  }
}