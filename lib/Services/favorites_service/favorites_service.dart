import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/crypto_detail_model.dart';

class FavoritesService {
  final _firestore = FirebaseFirestore.instance;


  Stream<List<Map<String, dynamic>>> getFavorites(String userId) {
    return _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  
  Future<void> addFavorite(String userId, CryptoDetail coin) async {
    final docRef = _firestore.collection('favorites').doc('${userId}_${coin.id}');
    await docRef.set({
      'userId': userId,
      'cryptoId': coin.id,
      'name': coin.name,
      'symbol': coin.symbol,
      'image': coin.image,
      'price': coin.currentPrice,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

 
  Future<void> removeFavorite(String userId, String cryptoId) async {
    final query = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .where('cryptoId', isEqualTo: cryptoId)
        .get();

    for (var doc in query.docs) {
      await doc.reference.delete();
    }
  }

  
  Future<bool> isFavorite(String userId, String cryptoId) async {
    final query = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .where('cryptoId', isEqualTo: cryptoId)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }
}
