abstract class ChatState {
  const ChatState();

  @override
  List<Object> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<Map<String, dynamic>> chats;

  const ChatLoaded(this.chats);

  @override
  List<Object> get props => [chats];
}

class ChatMessagesLoadedStream extends ChatState {
  final Stream<List<Map<String, dynamic>>> messagesStream;
  final String otherUserName;

  const ChatMessagesLoadedStream(this.messagesStream, this.otherUserName);

  @override
  List<Object> get props => [messagesStream, otherUserName];
}

class ChatMessagesLoaded extends ChatState {
  final List<Map<String, dynamic>> messages;
  final String otherUserName;

  const ChatMessagesLoaded(this.messages, this.otherUserName);

  @override
  List<Object> get props => [messages, otherUserName];
}

class ChatStarted extends ChatState {
  final String chatId;

  const ChatStarted(this.chatId);

  @override
  List<Object> get props => [chatId];
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object> get props => [message];
}

class ChatMessagesRead extends ChatState {
  final String chatId;

  const ChatMessagesRead(this.chatId);

  @override
  List<Object> get props => [chatId];
}

class ChatMessagesSent extends ChatState {
  final String chatId;

  const ChatMessagesSent(this.chatId);

  @override
  List<Object> get props => [chatId];
}

class ChatMessageSent extends ChatState {
  final Map<String, dynamic> newMessage;

  ChatMessageSent(this.newMessage);
}

class ChatMessageAdded extends ChatState {
  final Map<String, dynamic> newMessage;

  ChatMessageAdded(this.newMessage);
}

class ChatUnreadMessagesCountChanged extends ChatState {
  final int unreadMessagesCount;

  const ChatUnreadMessagesCountChanged(this.unreadMessagesCount);

  @override
  List<Object> get props => [unreadMessagesCount];
}

class ChatRecordingStarted extends ChatState {
  final String filePath;

  const ChatRecordingStarted(this.filePath);

  @override
  List<Object> get props => [filePath];
}

class ChatRecordingStopped extends ChatState {
  final String filePath;
  final Duration duration;

  const ChatRecordingStopped(this.filePath, this.duration);

  @override
  List<Object> get props => [filePath, duration];
}

class ChatRecordingCancelled extends ChatState {}

class ChatRecordingDurationChanged extends ChatState {
  final Duration duration;

  const ChatRecordingDurationChanged(this.duration);

  @override
  List<Object> get props => [duration];
}

class ChatUploading extends ChatState {}

class ChatAudioSent extends ChatState {
  final String audioUrl;

  const ChatAudioSent(this.audioUrl);

  @override
  List<Object> get props => [audioUrl];
}

class ChatAudioPlaying extends ChatState {
  final String url;

  const ChatAudioPlaying(this.url);

  @override
  List<Object> get props => [url];
}

class ChatAudioPaused extends ChatState {}

class ChatAudioStopped extends ChatState {}