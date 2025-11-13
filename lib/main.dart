import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daftar Produk dengan Filter & Pagination',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: const ProductListPage(),
    );
  }
}

class ProductListPage extends StatefulWidget {
  const ProductListPage({Key? key}) : super(key: key);

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _allProducts = List.generate(
    60,
    (i) => {
      'name': 'Stiker #${i + 1}',
      'price': 10000 + (i * 500),
      'category': ['Lucu', 'Retro', 'Minimalis'][i % 3],
      'image': 'https://picsum.photos/seed/${i + 1}/400/400',
    },
  );

  final int _pageSize = 10;
  int _currentMax = 10;
  String _selectedCategory = 'Semua';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent &&
        !_isLoading) {
      _loadMore();
    }
  }

  void _loadMore() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // simulasi delay
    setState(() {
      _currentMax = (_currentMax + _pageSize).clamp(0, _allProducts.length);
      _isLoading = false;
    });
  }

  String formatRupiah(int value) {
    final s = value.toString().split('').reversed.join();
    final parts = <String>[];
    for (var i = 0; i < s.length; i += 3) {
      parts.add(s.substring(i, i + 3 > s.length ? s.length : i + 3));
    }
    return 'Rp ' + parts.join('.').split('').reversed.join();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _selectedCategory == 'Semua'
        ? _allProducts
        : _allProducts
              .where((p) => p['category'] == _selectedCategory)
              .toList();

    final displayedProducts = filteredProducts.take(_currentMax).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Produk'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCategory,
                icon: const Icon(Icons.filter_list),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                    _currentMax = _pageSize;
                  });
                },
                items: const [
                  DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                  DropdownMenuItem(value: 'Lucu', child: Text('Lucu')),
                  DropdownMenuItem(value: 'Retro', child: Text('Retro')),
                  DropdownMenuItem(
                    value: 'Minimalis',
                    child: Text('Minimalis'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
          setState(() {
            _currentMax = _pageSize;
          });
        },
        child: ListView.builder(
          controller: _scrollController,
          itemCount: displayedProducts.length + 1,
          itemBuilder: (context, index) {
            if (index == displayedProducts.length) {
              return _isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : const SizedBox();
            }

            final p = displayedProducts[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ProductListTile(
                name: p['name'],
                price: formatRupiah(p['price']),
                category: p['category'],
                imageUrl: p['image'],
              ),
            );
          },
        ),
      ),
    );
  }
}

class ProductListTile extends StatelessWidget {
  final String name;
  final String price;
  final String category;
  final String imageUrl;

  const ProductListTile({
    Key? key,
    required this.name,
    required this.price,
    required this.category,
    required this.imageUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            imageUrl,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '$category\\n$price',
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.add_shopping_cart),
          onPressed: () {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Ditambahkan: $name')));
          },
        ),
      ),
    );
  }
}
