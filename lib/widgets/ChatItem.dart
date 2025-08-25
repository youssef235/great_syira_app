import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

class ChatItem extends StatelessWidget {
  final String chatId;
  final String userName;
  final String lastMessage;
  final String lastDate;
  final bool unread;
  final String imageUrl;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ChatItem({
    required this.chatId,
    required this.userName,
    required this.lastMessage,
    required this.lastDate,
    required this.unread,
    required this.imageUrl,
    required this.onTap,
    required this.onDelete,
    Key? key,
  }) : super(key: key);

  String shortenName(String fullName) {
    List<String> nameParts = fullName.split(' ');
    return nameParts.length > 2 ? '${nameParts[0]} ${nameParts[1]}' : fullName;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(chatId),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await _showDeleteDialog(context);
      },
      onDismissed: (direction) {
        onDelete();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                child: Row(
                  children: [
                    _buildAvatar(),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                shortenName(userName),
                                style: TextStyle(
                                  fontFamily: 'NeoSansArabic',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                formatDateTime(lastDate),
                                style: TextStyle(
                                  fontFamily: 'NeoSansArabic',
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  lastMessage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'NeoSansArabic',
                                    fontSize: 14,
                                    color: unread ? Colors.black87 : Colors.grey[600],
                                    fontWeight: unread ? FontWeight.w500 : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (unread)
                                Container(
                                  margin: EdgeInsets.only(left: 8),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      radius: 26,
      backgroundColor: Colors.grey[300],
      child: imageUrl.isNotEmpty
          ? ClipOval(
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          width: 52,
          height: 52,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.person,
            size: 26,
            color: Colors.grey[600],
          ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(child: CircularProgressIndicator());
          },
        ),
      )
          : Icon(
        Icons.person,
        size: 26,
        color: Colors.grey[600],
      ),
    );
  }

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: Colors.white,
            title: Text(
              'تأكيد الحذف',
              style: TextStyle(
                fontFamily: 'NeoSansArabic',
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            content: Text(
              'هل أنت متأكد من حذف هذه المحادثة؟ لا يمكن التراجع عن هذا الإجراء.',
              style: TextStyle(
                fontFamily: 'NeoSansArabic',
                color: Colors.grey[800],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'إلغاء',
                  style: TextStyle(
                    fontFamily: 'NeoSansArabic',
                    color: Colors.grey[600],
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'حذف',
                  style: TextStyle(
                    fontFamily: 'NeoSansArabic',
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String formatDateTime(dynamic date) {
    DateTime dateTime;

    if (date is String && date.isNotEmpty) {
      dateTime = DateTime.tryParse(date) ?? DateTime.now();
    } else if (date is DateTime) {
      dateTime = date;
    } else {
      return '';
    }

    return timeago.format(dateTime, locale: 'ar');
  }
}