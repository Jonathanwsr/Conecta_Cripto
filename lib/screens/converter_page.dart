import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/converter_service.dart';
import '../models/converter_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/bottom_drawer.dart';

class ConverterPage extends StatefulWidget {
  const ConverterPage({Key? key}) : super(key: key);

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final ConverterService _converterService = ConverterService();
  final TextEditingController _amountController = TextEditingController(text: '1');
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String? _error;
  ConversionResult? _result;
  bool _cryptoToFiat = true;

  final accentColor = const Color(0xFF00FFA3);
  final background = Colors.black;

  final List<Map<String, String>> _fiats = [
    {'code': 'usd', 'label': 'Dólar (USD)', 'symbol': '\$'},
    {'code': 'brl', 'label': 'Real (BRL)', 'symbol': 'R\$'},
    {'code': 'eur', 'label': 'Euro (EUR)', 'symbol': '€'},
  ];

  String _selectedCrypto = 'bitcoin';
  String _selectedFiat = 'brl';
  List<Map<String, String>> _cryptos = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadInitialCryptos();
    _searchController.addListener(_handleSearch);
  }

  Future<void> _loadInitialCryptos() async {
    setState(() {
      _cryptos = [
        {'id': 'bitcoin', 'label': 'Bitcoin (BTC)', 'icon': '🪙 '},
        {'id': 'ethereum', 'label': 'Ethereum (ETH)', 'icon': '🪙 '},
        {'id': 'ripple', 'label': 'Ripple (XRP)', 'icon': '🪙 '},
        {'id': 'tether', 'label': 'Tether (USDT)', 'icon': '🪙 '},
        {'id': 'bitcoin-cash', 'label': 'Bitcoin Cash (BCH)', 'icon': '🪙'},
        {'id': 'polkadot', 'label': 'Polkadot (DOT)', 'icon': '🪙 '},
        {'id': 'chainlink', 'label': 'Chainlink (LINK)', 'icon': '🪙 '},
        {'id': 'stellar', 'label': 'Stellar (XLM)', 'icon': '🪙 '},
        {'id': 'uniswap', 'label': 'Uniswap (UNI)', 'icon': '🪙 '},
        {'id': 'avalanche', 'label': 'Avalanche (AVAX)', 'icon': '🪙 '},
        {'id': 'dogecoin', 'label': 'Dogecoin (DOGE)', 'icon': '🪙 '},
        {'id': 'litecoin', 'label': 'Litecoin (LTC)', 'icon': '🪙 '},
        {'id': 'cardano', 'label': 'Cardano (ADA)', 'icon': '🪙 '},
        {'id': 'solana', 'label': 'Solana (SOL)', 'icon': '🪙 '},
        {'id': 'binancecoin', 'label': 'BNB (BNB)', 'icon': '🪙 '},
        {'id': 'dogecoin', 'label': 'Dogecoin (DOGE)', 'icon': '🪙 '},
        {'id': 'litecoin', 'label': 'Litecoin (LTC)', 'icon': '🪙 '},
        {'id': 'cardano', 'label': 'Cardano (ADA)', 'icon': '🪙 '},
        {'id': 'solana', 'label': 'Solana (SOL)', 'icon': '🪙 '},
        {'id': 'binancecoin', 'label': 'BNB (BNB)', 'icon': '🟡'},
      ];
    });
  }

  Future<void> _handleSearch() async {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      _loadInitialCryptos();
      return;
    }

    setState(() => _isSearching = true);

    try {
      final response = await http
          .get(Uri.parse('https://api.coingecko.com/api/v3/search?query=$query'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final coins = data['coins'] as List;
        setState(() {
          _cryptos = coins
              .map((c) => {
                    'id': c['id'].toString(),
                    'label': '${c['name']} (${c['symbol'].toString().toUpperCase()})',
                    'icon': '💰'
                  })
              .toList();
        });
      }
    } catch (_) {
      
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _doConvert() async {
    setState(() {
      _error = null;
      _result = null;
      _isLoading = true;
    });

    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      setState(() {
        _isLoading = false;
        _error = 'Informe um valor válido.';
      });
      return;
    }

    try {
      final conv = await _converterService.convert(
        from: _selectedCrypto,
        to: _selectedFiat,
      );
      setState(() => _result = conv);
    } catch (_) {
      setState(() => _error = 'Erro ao conectar à API. Tente novamente.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _formatNum(double n, {int decimals = 6}) {
    final s = n.toStringAsFixed(decimals);
    return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0.0;
    double displayed = 0.0;
    String displayedText = '';

    if (_result != null && amount > 0) {
      final price = _result!.price;
      if (_cryptoToFiat) {
        displayed = price * amount;
        final fiatSymbol = _fiats.firstWhere((f) => f['code'] == _selectedFiat)['symbol']!;
        displayedText = '$fiatSymbol ${_formatNum(displayed, decimals: 2)}';
      } else {
        if (price != 0) {
          final cryptoAmount = amount / price;
          displayed = cryptoAmount;
          displayedText =
              '${_formatNum(displayed, decimals: 8)} ${_selectedCrypto.toUpperCase()}';
        } else {
          displayedText = 'Preço inválido';
        }
      }
    }

    return Scaffold(
      backgroundColor: background,
      // --- CORES CORRIGIDAS AQUI ---
      drawer: AppDrawer(accentColor: accentColor, textColor: Colors.white),
      bottomSheet: BottomDrawer(accentColor: accentColor, textColor: Colors.white),
      // --- FIM DA CORREÇÃO ---
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor),
        title: Text(
          'Conversor',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: accentColor,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _cryptoToFiat = true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _cryptoToFiat ? accentColor : Colors.grey[850],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Crypto → Dinheiro',
                        style: GoogleFonts.poppins(
                          color: _cryptoToFiat ? Colors.black : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _cryptoToFiat = false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            !_cryptoToFiat ? accentColor : Colors.grey[850],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Dinheiro → Crypto',
                        style: GoogleFonts.poppins(
                          color: !_cryptoToFiat ? Colors.black : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Pesquisar criptomoeda (API CoinGecko)...',
                    hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
                    border: InputBorder.none,
                    suffixIcon: _isSearching
                        ? Padding(
                            padding: const EdgeInsets.all(10),
                            child: CircularProgressIndicator(color: accentColor, strokeWidth: 2),
                          )
                        : Icon(Icons.search, color: accentColor),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _cryptos.map((c) {
                  return ChoiceChip(
                    selectedColor: accentColor,
                    backgroundColor: Colors.grey[850],
                    label: Text(
                      c['label']!,
                      style: GoogleFonts.poppins(
                        color: _selectedCrypto == c['id']
                            ? Colors.black
                            : Colors.white,
                      ),
                    ),
                    selected: _selectedCrypto == c['id'],
                    onSelected: (_) => setState(() => _selectedCrypto = c['id']!),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),
              _buildDropdownCard(
                title: 'Moeda de Dinheiro',
                value: _selectedFiat,
                items: _fiats.map((f) {
                  return DropdownMenuItem(
                    value: f['code'],
                    child: Text(f['label']!,
                        style: GoogleFonts.poppins(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedFiat = v ?? _selectedFiat),
              ),
              const SizedBox(height: 16),
              _buildInputCard(controller: _amountController, label: 'Valor'),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isLoading ? null : _doConvert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text(
                        'Converter',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
              ),
              const SizedBox(height: 24),

              if (_error != null)
                _buildErrorCard(_error!)
              else if (_result != null)
                _buildResultCard(displayedText),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownCard({
    required String title,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        dropdownColor: Colors.grey[900],
        iconEnabledColor: accentColor,
        items: items,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: title,
          labelStyle: GoogleFonts.poppins(color: Colors.grey[400]),
          border: InputBorder.none,
        ),
        style: GoogleFonts.poppins(color: Colors.white),
      ),
    );
  }

  Widget _buildInputCard({required TextEditingController controller, required String label}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: GoogleFonts.poppins(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.grey[400]),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildErrorCard(String msg) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red[400],
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(14),
      child: Text(
        msg,
        style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildResultCard(String displayedText) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Resultado da Conversão',
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            displayedText.isNotEmpty ? displayedText : 'Insira um valor e pressione Converter',
            style: GoogleFonts.poppins(
              fontSize: 38,
              fontWeight: FontWeight.bold,
              color: accentColor,
              shadows: [
                Shadow(color: accentColor.withOpacity(0.6), blurRadius: 10),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}