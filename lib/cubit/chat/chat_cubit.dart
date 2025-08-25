import 'dart:async';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import 'package:audioplayers/audioplayers.dart';
import '../../firebase_services/FirebaseChatServices.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final FirebaseChatServices _firebaseService;
  final Record _audioRecord = Record();
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _recordingTimer;
  Duration _recordingDuration = Duration.zero;
  String _recordingPath = '';
  String? _currentlyPlayingUrl;
  final String _currentUserId;

  ChatCubit(this._firebaseService, this._currentUserId) : super(ChatInitial()) {
    initializeUnreadMessagesCount();
  }

  Stream<int>? unreadMessagesCountStream;

  void initializeUnreadMessagesCount() {
    unreadMessagesCountStream = FirebaseFirestore.instance
        .collection('chats')
        .where('users', arrayContains: _currentUserId)
        .snapshots()
        .map((snapshot) {
      int unreadCount = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final unreadUsers = List<String>.from(data['unread'] ?? []);
        if (unreadUsers.contains(_currentUserId)) {
          unreadCount++;
        }
      }
      return unreadCount;
    });
  }



  Future<void> startRecording() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      Directory appDocDirectory = await getApplicationDocumentsDirectory();
      _recordingPath = path.join(appDocDirectory.path, "${DateTime.now().millisecondsSinceEpoch}.m4a");

      try {
        await _audioRecord.start(path: _recordingPath);
        _recordingDuration = Duration.zero;
        _recordingTimer = Timer.periodic(Duration(seconds: 1), (timer) {
          _recordingDuration += Duration(seconds: 1);
          emit(ChatRecordingDurationChanged(_recordingDuration));
        });
        emit(ChatRecordingStarted(_recordingPath));
      } catch (e) {
        emit(ChatError("Error starting recording: $e"));
      }
    } else {
      emit(ChatError("Microphone permission denied"));
    }
  }

  Future<void> stopRecording() async {
    try {
      await _audioRecord.stop();
      _recordingTimer?.cancel();
      emit(ChatRecordingStopped(_recordingPath, _recordingDuration));
    } catch (e) {
      emit(ChatError("Error stopping recording: $e"));
    }
  }

  Future<void> cancelRecording() async {
    try {
      await _audioRecord.stop();
      _recordingTimer?.cancel();
      final file = File(_recordingPath);
      if (await file.exists()) {
        await file.delete();
      }
      emit(ChatRecordingCancelled());
    } catch (e) {
      emit(ChatError("Error cancelling recording: $e"));
    }
  }

  Future<void> sendAudio(String chatId) async {
    emit(ChatUploading());
    final file = File(_recordingPath);
    if (await file.exists()) {
      final storageRef = FirebaseStorage.instance
          .ref('chat_audio/${DateTime.now().millisecondsSinceEpoch}');
      final uploadTask = await storageRef.putFile(file);
      final audioUrl = await uploadTask.ref.getDownloadURL();

      final message = {
        'text': audioUrl,
        'sender': _currentUserId,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
        'type': 'audio',
        'duration': _recordingDuration.inSeconds,
      };
      await FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages').add(message);

      // تحديث حالة عدم القراءة للمستخدم الآخر
      final chatDoc = await FirebaseFirestore.instance.collection('chats').doc(chatId).get();
      final otherUserId = (chatDoc.data()?['users'] as List).firstWhere((id) => id != _currentUserId);
      await FirebaseFirestore.instance.collection('chats').doc(chatId).update({
        'unread': FieldValue.arrayUnion([otherUserId]),
        'lastMessage': 'تسجيل صوتي',
        'timestamp': FieldValue.serverTimestamp(),
      });

      emit(ChatAudioSent(audioUrl));
    }
  }

  Future<void> playAudio(String url) async {
    if (_currentlyPlayingUrl == url) {
      await _audioPlayer.pause();
      _currentlyPlayingUrl = null;
      emit(ChatAudioPaused());
    } else {
      await _audioPlayer.play(UrlSource(url));
      _currentlyPlayingUrl = url;
      emit(ChatAudioPlaying(url));
      _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
        if (state == PlayerState.completed) {
          _currentlyPlayingUrl = null;
          emit(ChatAudioStopped());
        }
      });
    }
  }

  Future<void> markMessagesAsRead(String chatId) async {
    final chatDoc = await FirebaseFirestore.instance.collection('chats').doc(chatId).get();

    if (chatDoc.exists) {
      // تحديث الرسائل غير المقروءة
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('isRead', isEqualTo: false)
          .where('sender', isNotEqualTo: _currentUserId)
          .get()
          .then((snapshot) {
        for (var doc in snapshot.docs) {
          doc.reference.update({'isRead': true});
        }
      });

      // تحديث قائمة unread في المحادثة
      await FirebaseFirestore.instance.collection('chats').doc(chatId).update({
        'unread': FieldValue.arrayRemove([_currentUserId]),
      });
    }
  }

  Future<void> pauseAudio() async {
    await _audioPlayer.pause();
    emit(ChatAudioPaused());
  }

  @override
  Future<void> close() {
    _audioPlayer.dispose();
    _audioRecord.dispose();
    _recordingTimer?.cancel();
    return super.close();
  }
}