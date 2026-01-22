import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finanzas_app/providers/category_provider.dart';
import 'package:finanzas_app/models/category.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final Category? category; // null = crear nueva, !null = editar existente
  
  const CategoryFormScreen({super.key, this.category});

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  String _selectedColor = '#FF5722';
  String _selectedIcon = 'category';
  bool _isLoading = false;

  // Colores predefinidos
  final List<String> _colors = [
    '#FF5722', '#2196F3', '#4CAF50', '#FF9800', '#9C27B0',
    '#607D8B', '#795548', '#E91E63', '#00BCD4', '#8BC34A',
    '#FFC107', '#673AB7', '#009688', '#CDDC39', '#FF6F00',
  ];

  // Iconos predefinidos
  final Map<String, IconData> _icons = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'movie': Icons.movie,
    'health_and_safety': Icons.health_and_safety,
    'shopping_cart': Icons.shopping_cart,
    'home_repair_service': Icons.home_repair_service,
    'category': Icons.category,
    'sports_soccer': Icons.sports_soccer,
    'school': Icons.school,
    'work': Icons.work,
    'home': Icons.home,
    'flight': Icons.flight,
    'pets': Icons.pets,
    'fitness_center': Icons.fitness_center,
    'local_pharmacy': Icons.local_pharmacy,
  };

  @override
  void initState() {
    super.initState();
    
    // Si estamos editando, prellenar campos
    if (widget.category != null) {
      _nombreController.text = widget.category!.nombre;
      _selectedColor = widget.category!.color;
      _selectedIcon = widget.category!.icono;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.category != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Categoría' : 'Nueva Categoría'),
        backgroundColor: Colors.orange,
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
                  labelText: 'Nombre de la categoría',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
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
              
              // Selector de color
              const Text(
                'Color',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colors.length,
                  itemBuilder: (context, index) {
                    final color = _colors[index];
                    final isSelected = color == _selectedColor;
                    
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _parseColor(color),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.black : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Selector de icono
              const Text(
                'Ícono',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                height: 120,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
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
                            ? _parseColor(_selectedColor).withOpacity(0.2)
                            : Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected 
                              ? _parseColor(_selectedColor) 
                              : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          iconData,
                          color: isSelected 
                            ? _parseColor(_selectedColor) 
                            : Colors.grey[600],
                          size: 24,
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const Spacer(),
              
              // Botón de guardar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveCategory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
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
                        isEditing ? 'Actualizar Categoría' : 'Crear Categoría',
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

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final nombre = _nombreController.text.trim();
      
      if (widget.category != null) {
        // Editar categoría existente
        await ref.read(categoryNotifierProvider.notifier).updateCategory(
          id: widget.category!.id!,
          nombre: nombre,
          color: _selectedColor,
          icono: _selectedIcon,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Categoría actualizada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Crear nueva categoría
        await ref.read(categoryNotifierProvider.notifier).createCategory(
          nombre: nombre,
          color: _selectedColor,
          icono: _selectedIcon,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Categoría creada exitosamente'),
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

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.substring(1, 7), radix: 16) + 0xFF000000);
    } catch (e) {
      return Colors.grey;
    }
  }
}