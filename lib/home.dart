import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/coin_model.dart';
import '../models/crypto_detail_model.dart';
import '../services/coingecko_service.dart';
import '../services/favorites_service/favorites_service.dart';
import '../screens/crypto_detail_page.dart';
import '../widgets/bottom_drawer.dart';
import '../widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  final String? email;

  const HomePage({Key? key, this.email}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CoinGeckoService _service = CoinGeckoService();
  final FavoritesService _favoritesService = FavoritesService();
  late Future<List<Coin>> _coinsFuture;
  final List<String> _favoriteIds = [];
  String? userId;

  @override
  void initState() {
    super.initState();
    _coinsFuture = _service.getTopCoins(perPage: 10);
    userId = FirebaseAuth.instance.currentUser?.uid;
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    if (userId == null) return;
    final snapshot = await _favoritesService.getFavorites(userId!).first;
    setState(() {
      _favoriteIds.clear();
      _favoriteIds.addAll(snapshot.map((f) => f['cryptoId'] as String));
    });
  }

  Future<void> _toggleFavorite(Coin coin) async {
    if (userId == null) return;

    final isFav = _favoriteIds.contains(coin.id);
    setState(() {
      isFav ? _favoriteIds.remove(coin.id) : _favoriteIds.add(coin.id);
    });

    try {
      if (isFav) {
        await _favoritesService.removeFavorite(userId!, coin.id);
      } else {
        final detail = CryptoDetail(
          id: coin.id,
          name: coin.name,
          symbol: coin.symbol,
          currentPrice: coin.currentPrice,
          marketCap: coin.marketCap,
          totalVolume: coin.totalVolume,
          change1h: 0,
          change24h: coin.changePercentage24h ?? 0,
          change7d: 0,
          homepage: '',
          twitter: '',
          reddit: '',
          github: '',
          image: coin.image,
        );
        await _favoritesService.addFavorite(userId!, detail);
      }
    } catch (e) {}
  }

  bool _isFavorite(String coinId) => _favoriteIds.contains(coinId);

  Future<void> _refresh() async {
    setState(() {
      _coinsFuture = _service.getTopCoins(perPage: 10);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    const backgroundColor = Color(0xFF050A0F);
    const textColor = Colors.white;
    const accentColor = Color.fromARGB(255, 121, 124, 123);

    final cardColor = const Color(0xFF0F1621);
    final borderColor = const Color(0xFF00FF9D).withOpacity(0.35);

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: backgroundColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'ConectaCrypto',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
            shadows: [
              Shadow(
                blurRadius: 18,
                color: Colors.white54,
              ),
            ],
          ),
        ),
      ),

      drawer: AppDrawer(
        email: widget.email ?? '',
        accentColor: const Color.fromARGB(255, 2, 4, 3),
        textColor: const Color.fromARGB(255, 2, 1, 1),
      ),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 60, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Mercado de Criptomoedas',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.white30,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Acompanhe os preços atualizados em tempo real.',
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 14 : 16,
                  color: Colors.white70,
                ),
              ),

              const SizedBox(height: 25),

              Expanded(
                child: FutureBuilder<List<Coin>>(
                  future: _coinsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Erro ao carregar criptomoedas:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      );
                    }

                    final coins = snapshot.data ?? [];
                    if (coins.isEmpty) {
                      return const Center(
                        child: Text(
                          'Nenhuma moeda encontrada.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _refresh,
                      backgroundColor: backgroundColor,
                      color: Colors.white,
                      child: GridView.builder(
                        padding: const EdgeInsets.only(top: 10),
                        itemCount: coins.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isMobile ? 1 : 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: isMobile ? 2.4 : 2.6,
                        ),
                        itemBuilder: (context, index) {
                          final coin = coins[index];
                          final isFav = _isFavorite(coin.id);

                          return Hero(
                            tag: coin.id,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: borderColor, width: 1.4),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.08),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => CryptoDetailPage(
                                            id: coin.id,
                                            name: coin.name,
                                            cryptoId: coin.id, 
                                          ),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 25,
                                            backgroundColor: Colors.white12,
                                            child: CircleAvatar(
                                              radius: 23,
                                              backgroundImage: NetworkImage(coin.image),
                                            ),
                                          ),
                                          const SizedBox(width: 16),

                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  coin.name,
                                                  style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 16,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                Text(
                                                  coin.symbol.toUpperCase(),
                                                  style: GoogleFonts.inter(
                                                    fontSize: 13,
                                                    color: Colors.white54,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),

                                                Text(
                                                  "\$${coin.currentPrice.toStringAsFixed(2)}",
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 18,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    shadows: [
                                                      Shadow(
                                                        blurRadius: 12,
                                                        color: Colors.white24,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: IconButton(
                                      icon: Icon(
                                        isFav ? Icons.favorite : Icons.favorite_border,
                                        color: isFav ? Colors.redAccent : Colors.white54,
                                      ),
                                      onPressed: () => _toggleFavorite(coin),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      bottomSheet: const BottomDrawer(
        accentColor: Color.fromARGB(255, 12, 10, 10),
        textColor: Colors.white,
      ),
    );
  }
}
