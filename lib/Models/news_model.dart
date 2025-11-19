class CryptoNews {
  final String title;
  final String description;
  final String projectName;
  final String user;
  final String createdAt;
  final String? projectImage;
  final String? articleUrl;

  CryptoNews({
    required this.title,
    required this.description,
    required this.projectName,
    required this.user,
    required this.createdAt,
    this.projectImage,
    this.articleUrl,
  });

  factory CryptoNews.fromJson(Map<String, dynamic> json) {
    return CryptoNews(
      title: json['project']['name'] ?? 'Atualização',
      description: json['description'] ?? 'Sem descrição disponível.',
      projectName: json['project']['symbol']?.toUpperCase() ?? '',
      user: json['user'] ?? 'Desconhecido',
      createdAt: json['created_at'] ?? '',
      projectImage: json['project']['image']['small'] ?? '',
      articleUrl: json['url'],
    );
  }
}
