import 'package:flutter/material.dart';
import 'package:finanzas_app/utils/navigation_bar_utils.dart';

/// Widget reutilizable para mostrar modales de selección que aparecen correctamente
/// por encima de cualquier elemento de navegación, incluyendo bottom navigation bars.
class SelectionBottomSheet<T> extends StatelessWidget {
  final String title;
  final List<T> items;
  final T? selectedItem;
  final Widget Function(T item) itemBuilder;
  final ValueChanged<T> onItemSelected;
  final double? maxHeight;

  const SelectionBottomSheet({
    super.key,
    required this.title,
    required this.items,
    this.selectedItem,
    required this.itemBuilder,
    required this.onItemSelected,
    this.maxHeight,
  });

  /// Método estático para mostrar el modal con las mejores prácticas de z-index y posicionamiento
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    T? selectedItem,
    required Widget Function(T item) itemBuilder,
    double? maxHeight,
  }) async {
    // Detectar automáticamente la altura de la barra de navegación del sistema
    final safeBottomPadding = NavigationBarUtils.getSafeBottomPadding(context);
    
    return await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: false, // Manejaremos nosotros el área segura
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      elevation: 12,
      enableDrag: true,
      isDismissible: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
        minHeight: 250,
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: safeBottomPadding > 0 ? safeBottomPadding + 8 : 24,
        ),
        child: SelectionBottomSheet<T>(
          title: title,
          items: items,
          selectedItem: selectedItem,
          itemBuilder: itemBuilder,
          onItemSelected: (item) => Navigator.of(context).pop(item),
          maxHeight: maxHeight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    
    // Calcular altura disponible considerando barras del sistema
    final availableHeight = mediaQuery.size.height - 
                           mediaQuery.viewInsets.top - 
                           mediaQuery.viewPadding.top - 
                           kToolbarHeight;
    
    final calculatedMaxHeight = maxHeight ?? (availableHeight * 0.7);
    
    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      constraints: BoxConstraints(
        maxHeight: calculatedMaxHeight,
        minHeight: 200,
        maxWidth: mediaQuery.size.width,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle visual para indicar que es arrastrable
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 16),
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Título del modal
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            if (items.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
            ],
            
            // Lista de opciones
            if (items.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 48,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'No hay opciones disponibles',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = item == selectedItem;
                    
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onItemSelected(item),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: isSelected 
                                ? theme.primaryColor.withOpacity(0.1)
                                : Colors.transparent,
                            border: isSelected 
                                ? Border.all(
                                    color: theme.primaryColor,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(child: itemBuilder(item)),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color: theme.primaryColor,
                                    size: 20,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
            // Botón de cancelar
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Extensión de conveniencia para BuildContext
extension SelectionBottomSheetExtension on BuildContext {
  /// Mostrar modal de selección de categorías
  Future<T?> showSelectionModal<T>({
    required String title,
    required List<T> items,
    T? selectedItem,
    required Widget Function(T item) itemBuilder,
    double? maxHeight,
  }) {
    return SelectionBottomSheet.show<T>(
      context: this,
      title: title,
      items: items,
      selectedItem: selectedItem,
      itemBuilder: itemBuilder,
      maxHeight: maxHeight,
    );
  }
}