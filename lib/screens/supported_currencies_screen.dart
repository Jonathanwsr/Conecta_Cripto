import 'package:flutter/material.dart';
import '../models/supported_currency_model.dart';
import '../services/supported_currency_service.dart';
import '../widgets/bottom_drawer.dart';
import '../widgets/app_drawer.dart'; // <--- CORRIGIDO AQUI

class SupportedCurrenciesScreen extends StatefulWidget {
  const SupportedCurrenciesScreen({super.key});

  @override
  State<SupportedCurrenciesScreen> createState() =>
      _SupportedCurrenciesScreenState();
}

class _SupportedCurrenciesScreenState
    extends State<SupportedCurrenciesScreen> {
  final SupportedCurrencyService _service = SupportedCurrencyService();

  List<SupportedCurrency> _allCurrencies = [];
  List<SupportedCurrency> _filteredCurrencies = [];

  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCurrencies();
    _searchController.addListener(_filterCurrencies);
  }

  Future<void> _loadCurrencies() async {
    try {
      final data = await _service.getSupportedCurrencies();
      setState(() {
        _allCurrencies = data;
        _filteredCurrencies = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Falha ao carregar moedas suportadas.";
        _isLoading = false;
      });
    }
  }

  void _filterCurrencies() {
    final q = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredCurrencies = q.isEmpty
          ? _allCurrencies
          : _allCurrencies
              .where((c) => c.code.toLowerCase().contains(q))
              .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

    
      drawer: AppDrawer(
       accentColor: Colors.black,
        textColor: const Color.fromARGB(255, 8, 7, 7),
      ),
      

      appBar: AppBar(
        title: const Text("Moedas Suportadas"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.greenAccent),
            )
          : _error != null
              ? Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.greenAccent, width: 1.4),
                          color: const Color(0xFF111111),
                        ),
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                "🔍",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: "Buscar moeda (ex: usd, brl, eur)...",
                                  hintStyle: TextStyle(color: Colors.white54),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _searchController.clear();
                                  _filterCurrencies();
                                },
                                child: const Padding(
                                  padding: EdgeInsets.only(right: 10),
                                  child: Text(
                                    "✖",
                                    style: TextStyle(
                                        color: Colors.redAccent, fontSize: 18),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      
                      Expanded(
                        child: _filteredCurrencies.isEmpty
                            ? const Center(
                                child: Text(
                                  "Nenhuma moeda encontrada.",
                                  style: TextStyle(color: Colors.white54),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _filteredCurrencies.length,
                                itemBuilder: (context, index) {
                                  final currency =
                                      _filteredCurrencies[index];

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0F0F0F),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.greenAccent.withOpacity(0.3),
                                      ),
                                    ),
                                    child: ListTile(
                                      leading: const Icon(Icons.monetization_on,
                                          color: Colors.greenAccent),
                                      title: Text(
                                        currency.code.toUpperCase(),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),

      
      bottomSheet: BottomDrawer(
        accentColor: Colors.black,
        textColor: Colors.white,
      ),
    );
  }
}