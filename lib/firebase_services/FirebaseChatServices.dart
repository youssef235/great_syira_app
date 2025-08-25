import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseChatServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Future<String> startChat({
    required String currentUserId,
    required String otherUserId,
    required String otherUserName,
    required String otherUserImageUrl,
  }) async {
    try {
      final existingChat = await _firestore
          .collection('chats')
          .where('users', arrayContains: currentUserId)
          .get();

      for (var doc in existingChat.docs) {
        final users = List<String>.from(doc['users']);
        if (users.contains(otherUserId)) {
          return doc.id;
        }
      }

      final newChat = await _firestore.collection('chats').add({
        'users': [currentUserId, otherUserId],
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'unread': [],
        'userInfo': {
          otherUserId: {
            'name': otherUserName,
            'imageUrl': otherUserImageUrl,
          }
        },
      });

      return newChat.id;
    } catch (e) {
      throw Exception('Failed to start chat: $e');
    }
  }
  Future<Map<String, dynamic>> getUserInfo(String userId) async {
    // في حالتك، جميع المستخدمين يأتون من API
    // يمكنك استدعاء API هنا إذا كنت بحاجة لمزيد من التفاصيل
    return {
      'id': userId,
      'name': 'User $userId', // سيتم استبدالها بالبيانات الحقيقية من API
      'imageUrl': ''
    };
  }
}