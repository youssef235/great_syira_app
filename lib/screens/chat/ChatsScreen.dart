import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../api_services/ApiClient.dart';
import '../../api_services/UserApiService.dart';
import '../../cubit/auth/AuthCubit.dart';
import '../../cubit/auth/AuthState.dart';
import '../../widgets/ChatItem.dart';
import '../../widgets/CustomAppBar.dart';
import 'ChatDetailScreen.dart';
import '../../cubit/chat/chat_cubit.dart';
import '../../firebase_services/FirebaseChatServices.dart';

class ChatsScreen extends StatelessWidget {
  final UserApiService _userApiService;
  final FirebaseChatServices _firebaseService;

  ChatsScreen({Key? key})
      : _userApiService = UserApiService(apiClient: ApiClient(baseUrl: 'https://ridenew-production-d802.up.railway.app/')),
        _firebaseService = FirebaseChatServices(),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final apiUserId = authState is AuthAuthenticated ? authState.userId : '';

        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: CustomAppBar(
            title: "الرسائل",
            actions: null
          ),
          body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('chats')
                .where('users', arrayContains: apiUserId)
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('حدث خطأ: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    "لا توجد محادثات بعد",
                    style: TextStyle(
                      fontFamily: 'NeoSansArabic',
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                );
              }

              final chats = snapshot.data!.docs;

              return ListView.builder(
                itemCount: chats.length,
                itemBuilder: (context, index) {
                  final chat = chats[index].data();
                  final chatId = chats[index].id;
                  final users = chat['users'] as List;
                  final otherUserId = users.firstWhere((id) => id != apiUserId);
                  final userInfo = chat['userInfo'] as Map<String, dynamic>?;

                  return FutureBuilder<Map<String, dynamic>>(
                    future: _getUserInfo(userInfo, otherUserId),
                    builder: (context, userSnapshot) {
                      if (userSnapshot.connectionState == ConnectionState.waiting) {
                        return ChatItem(
                          chatId: chatId,
                          userName: 'جاري التحميل...',
                          lastMessage: '...',
                          lastDate: '...',
                          unread: chat['unread']?.contains(apiUserId) ?? false,
                          imageUrl: '',
                          onTap: () {},
                          onDelete: () async {
                            await FirebaseFirestore.instance.collection('chats').doc(chatId).delete();
                          },
                        );
                      }

                      final userData = userSnapshot.data ?? {};
                      final userName = userData['name'] ?? 'مستخدم غير معروف';
                      final imageUrl = userData['imageUrl'] ?? '';

                      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('chats')
                            .doc(chatId)
                            .collection('messages')
                            .orderBy('timestamp', descending: true)
                            .limit(1)
                            .snapshots(),
                        builder: (context, messageSnapshot) {
                          String lastMessage = 'لا توجد رسائل';
                          String lastDate = '';

                          if (messageSnapshot.hasData && messageSnapshot.data!.docs.isNotEmpty) {
                            final lastMsg = messageSnapshot.data!.docs.first.data();
                            lastMessage = _getMessageText(lastMsg);
                            final timestamp = lastMsg['timestamp'] as Timestamp?;
                            lastDate = timestamp != null ? timestamp.toDate().toString() : '';
                          }

                          return ChatItem(
                            chatId: chatId,
                            userName: userName,
                            lastMessage: lastMessage,
                            lastDate: lastDate,
                            unread: chat['unread']?.contains(apiUserId) ?? false,
                            imageUrl: imageUrl,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                    create: (context) => ChatCubit(_firebaseService, apiUserId),
                                    child: ChatDetailScreen(
                                      chatId: chatId,
                                      apiUserId: apiUserId,
                                    ),
                                  ),
                                ),
                              );
                            },
                            onDelete: () async {
                              await FirebaseFirestore.instance.collection('chats').doc(chatId).delete();
                            },
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<Map<String, dynamic>> _getUserInfo(Map<String, dynamic>? userInfo, String otherUserId) async {
    if (userInfo != null && userInfo.containsKey(otherUserId)) {
      return {
        'name': userInfo[otherUserId]['name'] ?? 'مستخدم غير معروف',
        'imageUrl': userInfo[otherUserId]['imageUrl'] ?? '',
      };
    } else {
      return await _firebaseService.getUserInfo(otherUserId);
    }
  }

  String _getMessageText(Map<String, dynamic> message) {
    switch (message['type']) {
      case 'text':
        return message['text'] ?? '';
      case 'image':
        return 'صورة';
      case 'audio':
        return 'تسجيل صوتي';
      case 'document':
        return 'ملف';
      default:
        return 'رسالة';
    }
  }
}