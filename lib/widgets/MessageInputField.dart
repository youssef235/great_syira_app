// import 'package:flutter/material.dart';
// import '../../locallization/AppLocalizations.dart';
//
//
// class MessageInputField extends StatelessWidget {
//   final VoidCallback sendMessage;
//   final TextEditingController messageController;
//   final VoidCallback scrollToBottom;
//   final VoidCallback pickImage;
//   final VoidCallback pickDocument;
//   final VoidCallback startRecording;
//   final VoidCallback stopRecording;
//   final VoidCallback cancelRecording;
//   final bool isRecording;
//   final VoidCallback sendAudio;
//   final String recordingPath;
//   final Duration recordingDuration;
//   final bool isUploading;
//
//   const MessageInputField({
//     Key? key,
//     required this.sendMessage,
//     required this.messageController,
//     required this.scrollToBottom,
//     required this.pickImage,
//     required this.pickDocument,
//     required this.startRecording,
//     required this.stopRecording,
//     required this.cancelRecording,
//     required this.isRecording,
//     required this.sendAudio,
//     required this.recordingPath,
//     required this.recordingDuration,
//     required this.isUploading,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     bool canSendText = !isRecording && recordingPath.isEmpty;
//
//     return Padding(
//       padding: EdgeInsets.all(8.0),
//       child: Row(
//         children: [
//           if (canSendText)
//             CircleAvatar(
//               backgroundColor: Color(0xFF7C4DFF),
//               child: IconButton(
//                 icon: Icon(Icons.send, color: Colors.white),
//                 onPressed: () {
//                   sendMessage();
//                   scrollToBottom();
//                 },
//               ),
//             ),
//           SizedBox(width: 8),
//           Expanded(
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 15),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(30),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black12,
//                     blurRadius: 4,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: isRecording
//                   ? Center(
//                 child: Text(
//                   "${AppLocalizations.of(context).recordingDuration}: ${_formatDuration(recordingDuration)}",
//                   style: TextStyle(color: Colors.black),
//                 ),
//               )
//                   : TextField(
//                 controller: messageController,
//                 onSubmitted: (value) {
//                   sendMessage();
//                   scrollToBottom();
//                 },
//                 decoration: InputDecoration(
//                   hintText: AppLocalizations.of(context).typeMessage,
//                   hintStyle: TextStyle(color: Colors.grey),
//                   border: InputBorder.none,
//                 ),
//               ),
//             ),
//           ),
//           IconButton(
//             icon: Icon(Icons.photo, color: Color(0xFF7C4DFF)),
//             onPressed: pickImage,
//           ),
//           IconButton(
//             icon: Icon(Icons.attach_file, color: Color(0xFF7C4DFF)),
//             onPressed: pickDocument,
//           ),
//           IconButton(
//             icon: Icon(isRecording ? Icons.stop : Icons.mic, color: Color(0xFF7C4DFF)),
//             onPressed: isRecording ? stopRecording : startRecording,
//           ),
//           if (!isRecording && recordingPath.isNotEmpty)
//             IconButton(
//               icon: Icon(Icons.close, color: Colors.red),
//               onPressed: cancelRecording,
//             ),
//           if (isUploading)
//             Padding(
//               padding: EdgeInsets.only(left: 8.0),
//               child: CircularProgressIndicator(color: Color(0xFF7C4DFF)),
//             ),
//         ],
//       ),
//     );
//   }
//
//   String _formatDuration(Duration duration) {
//     String twoDigits(int n) => n.toString().padLeft(2, '0');
//     final minutes = twoDigits(duration.inMinutes.remainder(60));
//     final seconds = twoDigits(duration.inSeconds.remainder(60));
//     return "$minutes:$seconds";
//   }
// }