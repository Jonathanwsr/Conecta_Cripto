class CryptoDetail {
  final String id;
  final String name;
  final String symbol;
  final double currentPrice;
  final double marketCap;
  final double totalVolume;
  final double change1h;
  final double change24h;
  final double change7d;
  final String homepage;
  final String twitter;
  final String reddit;
  final String github;
  final String image;

  CryptoDetail({
    required this.id,
    required this.name,
    required this.symbol,
    required this.currentPrice,
    required this.marketCap,
    required this.totalVolume,
    required this.change1h,
    required this.change24h,
    required this.change7d,
    required this.homepage,
    required this.twitter,
    required this.reddit,
    required this.github,
    required this.image,
  });


  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    if (value is num) return value.toDouble();
    return 0.0;
  }

  factory CryptoDetail.fromJson(Map<String, dynamic> json) {
    final links = (json['links'] is Map) ? json['links'] as Map<String, dynamic> : <String, dynamic>{};
    // homepage can be a list; ensure we pick the first non-empty string
    String _parseHomepage(dynamic hp) {
      if (hp == null) return '';
      if (hp is String) return hp;
      if (hp is List && hp.isNotEmpty) {
        for (var item in hp) {
          if (item is String && item.isNotEmpty) return item;
        }
      }
      return '';
    }

    String _safeString(dynamic v) {
      if (v == null) return '';
      return v.toString();
    }

    String githubUrl = '';
    try {
      if (links['repos_url'] is Map) {
        final repos = links['repos_url'] as Map;
        if (repos['github'] is List && (repos['github'] as List).isNotEmpty) {
          githubUrl = _safeString((repos['github'] as List)[0]);
        }
      }
    } catch (_) {
      githubUrl = '';
    }

    final imageObj = json['image'];
    String imageUrl = '';
    if (imageObj is Map && imageObj['large'] != null) {
      imageUrl = _safeString(imageObj['large']);
    } else if (imageObj is String) {
      imageUrl = imageObj;
    }

    final marketData = json['market_data'] is Map ? json['market_data'] as Map : <String, dynamic>{};
    final currentPrice = marketData['current_price'] is Map ? marketData['current_price']['usd'] : null;
    final marketCap = marketData['market_cap'] is Map ? marketData['market_cap']['usd'] : null;
    final totalVolume = marketData['total_volume'] is Map ? marketData['total_volume']['usd'] : null;

    final change1h = marketData['price_change_percentage_1h_in_currency'] is Map
        ? marketData['price_change_percentage_1h_in_currency']['usd']
        : (marketData['price_change_percentage_1h'] ?? null);
    final change24h = marketData['price_change_percentage_24h_in_currency'] is Map
        ? marketData['price_change_percentage_24h_in_currency']['usd']
        : (marketData['price_change_percentage_24h'] ?? null);
    final change7d = marketData['price_change_percentage_7d_in_currency'] is Map
        ? marketData['price_change_percentage_7d_in_currency']['usd']
        : (marketData['price_change_percentage_7d'] ?? null);

    return CryptoDetail(
      id: _safeString(json['id']),
      name: _safeString(json['name']),
      symbol: _safeString(json['symbol']),
      currentPrice: _toDouble(currentPrice),
      marketCap: _toDouble(marketCap),
      totalVolume: _toDouble(totalVolume),
      change1h: _toDouble(change1h),
      change24h: _toDouble(change24h),
      change7d: _toDouble(change7d),
      homepage: _parseHomepage(links['homepage']),
      twitter: _safeString(links['twitter_screen_name']),
      reddit: _safeString(links['subreddit_url']),
      github: githubUrl,
      image: imageUrl,
    );
  }

 
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'symbol': symbol,
      'currentPrice': currentPrice,
      'marketCap': marketCap,
      'totalVolume': totalVolume,
      'change1h': change1h,
      'change24h': change24h,
      'change7d': change7d,
      'homepage': homepage,
      'twitter': twitter,
      'reddit': reddit,
      'github': github,
      'image': image,
    };
  }
}
