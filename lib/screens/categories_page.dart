import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/category_model.dart';
import '../services/category_service/category_service.dart';

import '../widgets/app_drawer.dart';
import '../widgets/bottom_drawer.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final CategoryService _categoryService = CategoryService();
  late Future<List<CryptoCategory>> _futureCategories;
  final NumberFormat _formatter = NumberFormat.compactCurrency(symbol: '\$');

  @override
  void initState() {
    super.initState();
    _futureCategories = _categoryService.fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
 
      backgroundColor: Colors.black,
   drawer: AppDrawer(
       accentColor: Colors.black,
        textColor: const Color.fromARGB(255, 8, 7, 7),
      ),
      
      bottomSheet: BottomDrawer(
         accentColor: Colors.black,
        textColor: Colors.white,
      ),
      

      appBar: AppBar(
        title: const Text('Categorias'),
       
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<CryptoCategory>>(
        future: _futureCategories,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
           
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar categorias: ${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent), 
                textAlign: TextAlign.center,
              ),
            );
          }

          final categories = snapshot.data ?? [];

          if (categories.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma categoria encontrada.',
                
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
            );
          }

          return RefreshIndicator(
            color: Colors.white, 
            backgroundColor: Colors.black,
            onRefresh: () async {
              setState(() {
                _futureCategories = _categoryService.fetchCategories();
              });
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                

                final change = category.marketCapChange24h;
                final changeColor = change >= 0 ? Colors.greenAccent : Colors.redAccent;

                
                return Card(
                  color: const Color.fromARGB(255, 22, 22, 22),
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0, 
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[850], 
                      child: Text(
                        category.name.isNotEmpty
                            ? category.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white, 
                        ),
                      ),
                    ),
                    title: Text(
                      category.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white, 
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Market Cap: ${_formatter.format(category.marketCap)}',
                            style: const TextStyle(color: Colors.white70), 
                          ),
                          Text(
                            '24h: ${category.marketCapChange24h.toStringAsFixed(2)}%',
                            style: TextStyle(color: changeColor), 
                          ),
                          Text(
                            'Top 3 moedas: ${category.top3Coins}',
                             style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}