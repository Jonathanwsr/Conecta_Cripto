import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Models/news_model.dart';
import '../services/news_service/news_service.dart';
import '../widgets/bottom_drawer.dart';
import '../widgets/app_drawer.dart';

class NewsPage extends StatefulWidget {
  final String coinId;
  final String coinName;

  const NewsPage({
    super.key,
    required this.coinId,
    required this.coinName,
  });

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final NewsService _newsService = NewsService();
  late Future<List<CryptoNews>> _futureNews;

  @override
  void initState() {
    super.initState();
    _futureNews = _newsService.fetchCryptoNews(widget.coinId);
  }

  Future<void> _refreshNews() async {
    setState(() {
      _futureNews = _newsService.fetchCryptoNews(widget.coinId);
    });
  }

  

  final backgroundColor = const Color(0xFF050A0F);
  final cardColor = const Color(0xFF0F1621);
  final borderColor = const Color(0xFF00FF9D);
  final textColor = Colors.white;



  Widget _buildErrorCard(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
          const SizedBox(height: 12),
          Text(
            'Ops!',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: Colors.white70,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
            onPressed: _refreshNews,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return RefreshIndicator(
      onRefresh: _refreshNews,
      color: Colors.white,
      backgroundColor: backgroundColor,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          const Icon(Icons.info_outline,
              color: Colors.white70, size: 60),
          const SizedBox(height: 12),
          Text(
            'Sem Notícias',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String pageTitle = widget.coinId == 'all'
        ? 'Notícias Recentes'
        : "Notícias • ${widget.coinName}";

    return Scaffold(
      backgroundColor: backgroundColor,


      drawer: AppDrawer(
        email: '',
        accentColor: Colors.black,
        textColor: const Color.fromARGB(255, 11, 9, 9),
      ),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        title: Text(
          pageTitle,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(
                blurRadius: 14,
                color: Colors.white24,
              )
            ],
          ),
        ),
      ),

      body: FutureBuilder<List<CryptoNews>>(
        future: _futureNews,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorCard(
              'Erro ao carregar notícias.\nTente novamente mais tarde.',
            );
          }

          final newsList = snapshot.data ?? [];

          if (newsList.isEmpty) {
            return _buildEmptyState(
              'Nenhuma atualização no momento.\nPuxe para atualizar.',
            );
          }

          final first = newsList.first;
          final isSystemMessage = first.user == 'Sistema' &&
              first.description
                  .toLowerCase()
                  .contains('não tem notícias');

          if (isSystemMessage) {
            return _buildEmptyState(first.description);
          }

          return RefreshIndicator(
            onRefresh: _refreshNews,
            color: Colors.white,
            backgroundColor: backgroundColor,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: borderColor.withOpacity(0.35),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.06),
                        blurRadius: 10,
                      ),
                    ],
                  ),

                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),

                    leading: (news.projectImage != null &&
                            news.projectImage!.isNotEmpty)
                        ? CircleAvatar(
                            radius: 28,
                            backgroundImage: NetworkImage(news.projectImage!),
                          )
                        : const CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.white12,
                            child: Icon(Icons.article, color: Colors.white),
                          ),

                    title: Text(
                      news.title,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),

                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            news.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Por ${news.user} • ${news.createdAt.split("T").first}',
                            style: GoogleFonts.inter(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    trailing: const Icon(
                      Icons.open_in_new,
                      color: Colors.white70,
                    ),

                    onTap: (news.articleUrl != null &&
                            news.articleUrl!.isNotEmpty)
                        ? () async {
                            final uri = Uri.parse(news.articleUrl!);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          }
                        : null,
                  ),
                );
              },
            ),
          );
        },
      ),

      bottomSheet: const BottomDrawer(
        accentColor: Colors.black,
        textColor: Colors.white,
      ),
    );
  }
}
