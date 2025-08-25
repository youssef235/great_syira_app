import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../firebase_services/FirebaseChatServices.dart';
import '../../cubit/chat/chat_cubit.dart';
import '../../cubit/chat/chat_state.dart';
import '../../widgets/CustomAppBar.dart';
import 'package:http/http.dart' as http;

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String apiUserId;

  const ChatDetailScreen({Key? key, required this.chatId, required this.apiUserId}) : super(key: key);

  @override
  _ChatDetailScreenState createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseChatServices _firebaseService = FirebaseChatServices();
  String _otherUserName = '';
  String _otherUserImageUrl = '';
  String _otherUserProfession = '';
  bool _imageExists = false;

  @override
  void initState() {
    super.initState();
    _loadOtherUserInfo();
    context.read<ChatCubit>().markMessagesAsRead(widget.chatId);
    _checkImageExistence();
  }

  Future<void> _checkImageExistence() async {
    final url = _otherUserImageUrl; // URL of the image

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          _imageExists = true;  // Image exists on the server
        });
      } else {
        setState(() {
          _imageExists = false; // Image does not exist
        });
      }
    } catch (e) {
      setState(() {
        _imageExists = false; // Error during checking the image
      });
    }
  }

  Future<void> _loadOtherUserInfo() async {
    final chatDoc = await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).get();
    if (chatDoc.exists) {
      final data = chatDoc.data()!;
      final users = data['users'] as List;
      final otherUserId = users.firstWhere((id) => id != widget.apiUserId);
      final userInfo = data['userInfo'] as Map<String, dynamic>?;

      if (userInfo != null && userInfo.containsKey(otherUserId)) {
        setState(() {
          _otherUserName = userInfo[otherUserId]['name'] ?? 'مستخدم غير معروف';
          _otherUserImageUrl = userInfo[otherUserId]['imageUrl'] ?? '';
          _otherUserProfession = userInfo[otherUserId]['serviceType'] ?? '';
        });
      } else {
        final userInfoFallback = await _firebaseService.getUserInfo(otherUserId);
        setState(() {
          _otherUserName = userInfoFallback['name'] ?? 'مستخدم غير معروف';
          _otherUserImageUrl = userInfoFallback['imageUrl'] ?? '';
          _otherUserProfession = userInfoFallback['profession'] ?? '';
        });
      }
    }
  }

  Future<void> _sendMessage({String? type, String? content, int? duration}) async {
    if (_messageController.text.isNotEmpty || content != null) {
      final message = {
        'text': content ?? _messageController.text,
        'sender': widget.apiUserId,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
        'type': type ?? 'text',
        if (duration != null) 'duration': duration,
      };

      await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .add(message);

      final chatDoc = await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).get();
      final otherUserId = (chatDoc.data()?['users'] as List).firstWhere((id) => id != widget.apiUserId);

      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).update({
        'unread': FieldValue.arrayUnion([otherUserId]),
        'lastMessage': type == 'text' ? _messageController.text : _getMessageTypeText(type),
        'timestamp': FieldValue.serverTimestamp(),
      });

      _messageController.clear();
      _scrollToBottom();
    }
  }

  String _getMessageTypeText(String? type) {
    switch (type) {
      case 'image': return 'صورة';
      case 'document': return 'ملف';
      case 'audio': return 'تسجيل صوتي';
      default: return 'رسالة جديدة';
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      if (await file.exists()) {
        final storageRef = FirebaseStorage.instance
            .ref('chat_images/${DateTime.now().millisecondsSinceEpoch}');
        final uploadTask = await storageRef.putFile(file);
        final imageUrl = await uploadTask.ref.getDownloadURL();

        await _sendMessage(type: 'image', content: imageUrl);
      }
    }
  }

  Future<void> _pickDocument() async {
    if (await Permission.storage.request().isGranted) {
      try {
        final result = await FilePicker.platform.pickFiles(type: FileType.any);
        if (result != null && result.files.isNotEmpty) {
          final file = File(result.files.single.path!);
          if (await file.exists()) {
            final storageRef = FirebaseStorage.instance
                .ref('chat_documents/${DateTime.now().millisecondsSinceEpoch}');
            final uploadTask = await storageRef.putFile(file);
            final docUrl = await uploadTask.ref.getDownloadURL();

            await _sendMessage(type: 'document', content: docUrl);
          }
        }
      } catch (e) {
        print("Failed to pick document: $e");
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  String formatDateTime(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return timeago.format(dateTime, locale: 'ar');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: _otherUserName,
        leading: CircleAvatar(
          radius: 30,
          backgroundImage: _imageExists
              ? NetworkImage(_otherUserImageUrl)  // Display the image if it exists
              : null,
          child: !_imageExists  // If the image does not exist, show an icon
              ? Icon(Icons.person, size: 30, color: Colors.white)
              : null,
        )
        ,
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              // Implement additional actions
            },
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('chats')
                    .doc(widget.chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(fontFamily: 'NeoSansArabic')));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text("لا توجد رسائل بعد", style: TextStyle(fontFamily: 'NeoSansArabic')));
                  }
                  final messages = snapshot.data!.docs;

                  for (var doc in messages) {
                    final data = doc.data();
                    if (data['sender'] != widget.apiUserId && data['isRead'] == false) {
                      doc.reference.update({'isRead': true});
                      FirebaseFirestore.instance.collection('chats').doc(widget.chatId).update({
                        'unread': FieldValue.arrayRemove([widget.apiUserId]),
                      });
                    }
                  }

                  return Directionality(
                    textDirection: TextDirection.rtl,
                    child: ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final data = message.data();
                        final isMe = data['sender'] == widget.apiUserId;
                        final timestamp = (data['timestamp'] as Timestamp?) ?? Timestamp.now();
                        final formattedTimestamp = formatDateTime(timestamp);

                        return Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                            decoration: BoxDecoration(
                              color: isMe ? Colors.blueAccent : Colors.grey[300],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                              children: [
                                if (data['type'] == 'text')
                                  Text(
                                    data['text'],
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black,
                                      fontFamily: 'NeoSansArabic',
                                    ),
                                  ),

                                if (data['type'] == 'image')
                                  GestureDetector(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => Dialog(
                                          backgroundColor: Colors.transparent,
                                          child: InteractiveViewer(
                                            panEnabled: false,
                                            boundaryMargin: EdgeInsets.all(20),
                                            minScale: 0.5,
                                            maxScale: 4,
                                            child: Image.network(data['text']),
                                          ),
                                        ),
                                      );
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        data['text'],
                                        width: 150,
                                        height: 150,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                if (data['type'] == 'document')
                                  GestureDetector(
                                    onTap: () {},
                                    child: Text(
                                      'ملف',
                                      style: TextStyle(
                                        color: isMe ? Colors.white : Colors.black,
                                        fontFamily: 'NeoSansArabic',
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                if (data['type'] == 'audio')
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          context.read<ChatCubit>().playAudio(data['text']);
                                        },
                                        child: BlocBuilder<ChatCubit, ChatState>(
                                          builder: (context, state) {
                                            return Icon(
                                              (state is ChatAudioPlaying && state.url == data['text'])
                                                  ? Icons.pause_circle_outline
                                                  : Icons.play_circle_outline,
                                              color: isMe ? Colors.white : Colors.black,
                                            );
                                          },
                                        ),
                                      ),
                                      Text(
                                        "مدة التسجيل: ${_formatDuration(Duration(seconds: data['duration']))}",
                                        style: TextStyle(
                                          color: isMe ? Colors.white70 : Colors.black54,
                                          fontSize: 10,
                                          fontFamily: 'NeoSansArabic',
                                        ),
                                      ),
                                    ],
                                  ),
                                SizedBox(height: 5),
                                Text(
                                  isMe ? '' : _otherUserName,
                                  style: TextStyle(
                                    color: isMe ? Colors.white70 : Colors.black54,
                                    fontSize: 12,
                                    fontFamily: 'NeoSansArabic',
                                  ),
                                ),
                                Text(
                                  formattedTimestamp,
                                  style: TextStyle(
                                    color: isMe ? Colors.white70 : Colors.black54,
                                    fontSize: 10,
                                    fontFamily: 'NeoSansArabic',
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
            BlocBuilder<ChatCubit, ChatState>(
              builder: (context, state) {
                bool isRecording = state is ChatRecordingStarted || state is ChatRecordingDurationChanged;
                bool isRecordingStopped = state is ChatRecordingStopped;
                String recordingPath = isRecordingStopped ? (state).filePath : '';
                Duration recordingDuration = isRecording
                    ? (state is ChatRecordingStarted
                    ? Duration.zero
                    : (state as ChatRecordingDurationChanged).duration)
                    : Duration.zero;

                return Column(
                  children: [
                    MessageInputField(
                      sendMessage: _sendMessage,
                      messageController: _messageController,
                      scrollToBottom: _scrollToBottom,
                      pickImage: _pickImage,
                      pickDocument: _pickDocument,
                      startRecording: () => context.read<ChatCubit>().startRecording(),
                      stopRecording: () => context.read<ChatCubit>().stopRecording(),
                      isRecording: isRecording,
                      sendAudio: () {
                        if (state is ChatRecordingStopped) {
                          context.read<ChatCubit>().sendAudio(widget.chatId);
                        }
                      },
                      cancelRecording: () => context.read<ChatCubit>().cancelRecording(),
                      recordingPath: recordingPath,
                      recordingDuration: recordingDuration,
                      isUploading: state is ChatUploading,
                    ),
                    if (isRecordingStopped)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.read<ChatCubit>().sendAudio(widget.chatId);
                          },
                          icon: Icon(Icons.send),
                          label: Text(
                            "إرسال التسجيل",
                            style: TextStyle(
                              color: Color(0xFF160B48),
                              fontFamily: 'NeoSansArabic',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[200],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class MessageInputField extends StatelessWidget {
  final Function({String? type, String? content, int? duration}) sendMessage;
  final TextEditingController messageController;
  final VoidCallback scrollToBottom;
  final VoidCallback pickImage;
  final VoidCallback pickDocument;
  final VoidCallback startRecording;
  final VoidCallback stopRecording;
  final VoidCallback cancelRecording;
  final bool isRecording;
  final VoidCallback sendAudio;
  final String recordingPath;
  final Duration recordingDuration;
  final bool isUploading;

  const MessageInputField({
    Key? key,
    required this.sendMessage,
    required this.messageController,
    required this.scrollToBottom,
    required this.pickImage,
    required this.pickDocument,
    required this.startRecording,
    required this.stopRecording,
    required this.cancelRecording,
    required this.isRecording,
    required this.sendAudio,
    required this.recordingPath,
    required this.recordingDuration,
    required this.isUploading,
  }) : super(key: key);

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    bool canSendText = !isRecording && recordingPath.isEmpty;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  if (canSendText)
                    IconButton(
                      icon: Transform.rotate(
                        angle: 3.1416,
                        child: Icon(Icons.send),
                      ),
                      onPressed: () {
                        sendMessage();
                        scrollToBottom();
                      },
                    ),

                  IconButton(
                    icon: Icon(
                      isRecording ? Icons.stop : Icons.mic,
                      color: isRecording ? Colors.red : Colors.grey,
                    ),
                    onPressed: isRecording ? stopRecording : startRecording,
                  ),
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: pickDocument,
                  ),
                  Expanded(
                    child: isRecording
                        ? Center(
                      child: Text(
                        "مدة التسجيل: ${_formatDuration(recordingDuration)}",
                        style: const TextStyle(
                          fontFamily: 'NeoSansArabic',
                          color: Colors.black,
                        ),
                      ),
                    )
                        : TextField(
                      controller: messageController,
                      style: const TextStyle(fontFamily: 'NeoSansArabic'),
                      onSubmitted: (value) {
                        sendMessage();
                        scrollToBottom();
                      },
                      decoration: const InputDecoration(
                        hintText: 'أكتب رسالتك',
                        hintStyle: TextStyle(fontFamily: 'NeoSansArabic'),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!isRecording && recordingPath.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: cancelRecording,
            ),
          if (isUploading)
            const Padding(
              padding: EdgeInsets.only(left: 8.0),
              child: CircularProgressIndicator(),
            ),
          IconButton(
            icon: const Icon(Icons.photo_outlined, color: Colors.black),
            onPressed: pickImage,
          ),
        ],
      ),
    );
  }
}