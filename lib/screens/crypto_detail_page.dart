import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/crypto_detail_model.dart';
import '../services/coingecko_service.dart';
import '../services/favorites_service/favorites_service.dart';
import '../widgets/crypto_chart.dart';
import 'news_page.dart';

class CryptoDetailPage extends StatefulWidget {
  final String id;
  final String name;

  const CryptoDetailPage({super.key, required this.id, required this.name, required String cryptoId});

  @override
  State<CryptoDetailPage> createState() => _CryptoDetailPageState();
}

class _CryptoDetailPageState extends State<CryptoDetailPage> {
  final CoinGeckoService _service = CoinGeckoService();
  final FavoritesService _favoriteService = FavoritesService();

  late Future<CryptoDetail> _detail;
  late Future<List<Map<String, dynamic>>> _chart;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _checkFavoriteStatus();
  }

  void _loadData() {
    _detail = _service.fetchCryptoDetail(widget.id);
    _chart = _service.fetchMarketChart(widget.id);
  }

  Future<void> _checkFavoriteStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final exists = await _favoriteService.isFavorite(user.uid, widget.id);
    setState(() => _isFavorite = exists);
  }

  Future<void> _toggleFavorite(CryptoDetail crypto) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você precisa estar logado para favoritar.')),
      );
      return;
    }

    final userId = user.uid;

    if (_isFavorite) {
      await _favoriteService.removeFavorite(userId, crypto.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removido dos favoritos 💔')),
      );
    } else {
      await _favoriteService.addFavorite(userId, crypto);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicionado aos favoritos ❤️')),
      );
    }

    setState(() => _isFavorite = !_isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    const accentColor = Colors.black;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          widget.name,
          style: GoogleFonts.poppins(
            color: accentColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: accentColor),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.redAccent : Colors.black54,
            ),
            onPressed: () async {
              final data = await _detail;
              _toggleFavorite(data);
            },
          ),
        ],
      ),
      body: FutureBuilder<CryptoDetail>(
        future: _detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: accentColor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar dados.\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Nenhum dado encontrado.'));
          }

          final crypto = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async => setState(() => _loadData()),
            color: accentColor,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 60,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.grey[100],
                    backgroundImage: NetworkImage(crypto.image),
                    onBackgroundImageError: (_, __) =>
                        const Icon(Icons.error, size: 50),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${crypto.name} (${crypto.symbol.toUpperCase()})',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '\$${crypto.currentPrice.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),


                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _chart,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator(color: accentColor);
                      }
                      if (snapshot.hasError || !snapshot.hasData) {
                        return const Text('Erro ao carregar gráfico');
                      }
                      return CryptoChart(data: snapshot.data!);
                    },
                  ),
                  const SizedBox(height: 25),

                  // Mudanças percentuais
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildChange('1h', crypto.change1h),
                      _buildChange('24h', crypto.change24h),
                      _buildChange('7d', crypto.change7d),
                    ],
                  ),
                  const SizedBox(height: 30),

                
                  ElevatedButton.icon(
                    icon: const Icon(Icons.article_outlined),
                    label: const Text('Ver Notícias'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NewsPage(
                            coinId: crypto.id,
                            coinName: crypto.name,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 30),
                  _buildInfoTile('Market Cap',
                      '\$${_formatNumber(crypto.marketCap)}'),
                  _buildInfoTile('Volume Total',
                      '\$${_formatNumber(crypto.totalVolume)}'),
                  const Divider(height: 30, thickness: 1),
                  _buildLink('🌐 Site Oficial', crypto.homepage),
                  _buildLink(
                    '🐦 Twitter',
                    crypto.twitter.isNotEmpty
                        ? 'https://twitter.com/${crypto.twitter}'
                        : '',
                  ),
                  _buildLink('💬 Reddit', crypto.reddit),
                  _buildLink('💻 GitHub', crypto.github),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChange(String label, double value) {
    return Column(
      children: [
        Text(label,
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
        Text(
          '${value.toStringAsFixed(2)}%',
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: value >= 0 ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return ListTile(
      title: Text(
        title,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
      trailing: Text(
        value,
        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
      ),
    );
  }

  String _formatNumber(double num) {
    if (num >= 1e12) return '${(num / 1e12).toStringAsFixed(2)} T';
    if (num >= 1e9) return '${(num / 1e9).toStringAsFixed(2)} B';
    if (num >= 1e6) return '${(num / 1e6).toStringAsFixed(2)} M';
    if (num >= 1e3) return '${(num / 1e3).toStringAsFixed(2)} K';
    return num.toStringAsFixed(2);
  }

  Widget _buildLink(String label, String url) {
    if (url.isEmpty) return const SizedBox.shrink();
    return ListTile(
      title: Text(label, style: GoogleFonts.poppins()),
      trailing: const Icon(Icons.open_in_new, color: Colors.black54),
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Não foi possível abrir o link')),
          );
        }
      },
    );
  }
}
