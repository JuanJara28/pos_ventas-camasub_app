import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/product_provider.dart';
import '../../../core/widgets/status_bar_wrapper.dart';

class ProductsExploreScreen extends StatefulWidget {
  const ProductsExploreScreen({super.key});

  @override
  State<ProductsExploreScreen> createState() => _ProductsExploreScreenState();
}

class _ProductsExploreScreenState extends State<ProductsExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ProductProvider>().cargarInicial());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LightStatusBarWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Productos'),
          backgroundColor: const Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Consumer<ProductProvider>(
          builder: (context, provider, _) {
            return RefreshIndicator(
              onRefresh: provider.refrescar,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => provider.buscar(v),
                    decoration: InputDecoration(
                      hintText: 'Buscar productos por nombre o código',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Resultados de búsqueda
                  if (provider.resultadosBusqueda.isNotEmpty) ...[
                    const Text(
                      'Resultados',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...provider.resultadosBusqueda.map(_buildItem).toList(),
                    const SizedBox(height: 24),
                  ],

                  // Más comprados
                  const Text(
                    'Más comprados',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (provider.masComprados.isEmpty && provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (provider.masComprados.isEmpty)
                    const Text('No hay datos')
                  else
                    ...provider.masComprados.map(_buildItem).toList(),

                  const SizedBox(height: 24),
                  const Text(
                    'Todos',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (provider.productos.isEmpty && provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (provider.productos.isEmpty)
                    const Text('No hay productos')
                  else
                    ...provider.productos.map(_buildItem).toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildItem(producto) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      title: Text(producto.nombre),
      subtitle: Text(_formatMoney(producto.precioVenta)),
      leading: const Icon(Icons.shopping_cart_outlined),
    );
  }

  String _formatMoney(double v) {
    return '\$' +
        v
            .toStringAsFixed(0)
            .replaceAllMapped(RegExp(r"\B(?=(\d{3})+(?!\d))"), (m) => ',');
  }
}
