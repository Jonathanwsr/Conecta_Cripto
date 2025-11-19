import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/crypto_detail_model.dart';
import '../screens/crypto_detail_page.dart';
import '../services/favorites_service/favorites_service.dart';
import '../widgets/bottom_drawer.dart';
import '../widgets/app_drawer.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage>
    with SingleTickerProviderStateMixin {
  final FavoritesService _favoritesService = FavoritesService();
  List<CryptoDetail> _favorites = [];
  bool _loading = true;
  String? userId;

  late AnimationController _heartController;

  @override
  void initState() {
    super.initState();
    userId = FirebaseAuth.instance.currentUser?.uid;
    _loadFavorites();

    _heartController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
      lowerBound: 0.8,
      upperBound: 1.4,
    );
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    if (userId == null) return;
    _favoritesService.getFavorites(userId!).listen((data) {
      setState(() {
        _favorites = data.map((f) => CryptoDetail.fromJson(f)).toList();
        _loading = false;
      });
    });
  }

  Future<void> _removeFavorite(String cryptoId) async {
    if (userId == null) return;
    await _favoritesService.removeFavorite(userId!, cryptoId);
    _heartController.forward(from: 0.8);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Criptomoeda removida dos favoritos 💔'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    const backgroundColor = Color(0xFF050A0F);
    const textColor = Colors.white;
    const accentColor = Color(0xFF00FF9D);
    final cardColor = const Color(0xFF0F1621);
    final borderColor = accentColor.withOpacity(0.35);

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: backgroundColor,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'Favoritos ❤️',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        leading: Builder(
          builder: (ctx) {
            return IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            );
          },
        ),
      ),

      drawer: AppDrawer(
        email: FirebaseAuth.instance.currentUser?.email ?? '',
        accentColor: const Color.fromARGB(255, 2, 4, 3),
        textColor: const Color.fromARGB(255, 2, 1, 1),
      ),

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00FF9D)),
            )
          : _favorites.isEmpty
              ? Center(
                  child: Text(
                    'Nenhuma criptomoeda favoritada ainda',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 12 : 40,
                    vertical: 16,
                  ),
                  child: GridView.builder(
                    itemCount: _favorites.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isMobile ? 1 : 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: isMobile ? 2.5 : 2.8,
                    ),
                    itemBuilder: (context, index) {
                      final crypto = _favorites[index];

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor, width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.03),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            try {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CryptoDetailPage(
                                    id: crypto.id,
                                    name: crypto.name,
                                    cryptoId: crypto.id, // 🔥 ADICIONADO – obrigatório
                                  ),
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Erro ao abrir detalhes: $e'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Hero(
                                  tag: crypto.id,
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white12,
                                      border: Border.all(
                                          color: Colors.white12, width: 1),
                                    ),
                                    child: CircleAvatar(
                                      radius: 24,
                                      backgroundImage:
                                          NetworkImage(crypto.image),
                                      backgroundColor: Colors.transparent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        crypto.name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          color: textColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        crypto.symbol.toUpperCase(),
                                        style: GoogleFonts.inter(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "\$${crypto.currentPrice.toStringAsFixed(2)}",
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 8,
                                              color: Colors.white24,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ScaleTransition(
                                  scale: CurvedAnimation(
                                    parent: _heartController,
                                    curve: Curves.elasticOut,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.favorite,
                                        color: Colors.redAccent),
                                    onPressed: () =>
                                        _removeFavorite(crypto.id),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

      bottomSheet: const BottomDrawer(
        accentColor: Color.fromARGB(255, 4, 5, 5),
        textColor: Colors.white,
      ),
    );
  }
}
