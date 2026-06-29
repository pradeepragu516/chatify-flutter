import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/chat_page_provider.dart';
import '../models/chat.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';
import '../providers/authentication_provider.dart';

class ChatPage extends StatefulWidget {
  final Chat chat;
  ChatPage({required this.chat});

  @override
  State<StatefulWidget> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  late double _deviceHeight, _deviceWidth;
  late AuthenticationProvider _auth;
  late ChatPageProvider _pageProvider;
  late GlobalKey<FormState> _messageFormState;
  late ScrollController _messagesListViewController;
  late TextEditingController _messageController;
  late AnimationController _sendButtonController;
  bool _isTyping = false;
  bool _showBackgroundImage = true;

  @override
  void initState() {
    super.initState();
    _messageFormState = GlobalKey<FormState>();
    _messagesListViewController = ScrollController();
    _messageController = TextEditingController();
    _sendButtonController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );
    _messageController.addListener(() {
      setState(() {
        _isTyping = _messageController.text.isNotEmpty;
        if (_isTyping) _sendButtonController.forward();
        else _sendButtonController.reverse();
      });
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _sendButtonController.dispose();
    _messagesListViewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    _auth = Provider.of<AuthenticationProvider>(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ChatPageProvider>(
          create: (_) => ChatPageProvider(widget.chat.uid, _auth, _messagesListViewController),
        ),
      ],
      child: _buildUI(),
    );
  }

  Widget _buildUI() {
    return Builder(builder: (BuildContext _context) {
      _pageProvider = _context.watch<ChatPageProvider>();
      return Scaffold(
        backgroundColor: Color(0xFFF5F7FA),
        appBar: _buildAppBar(),
        body: Column(
          children: [
            Expanded(child: _messagesListView()),
            _sendMessageForm(),
          ],
        ),
      );
    });
  }

  PreferredSizeWidget _buildAppBar() {
    List<ChatUser> _recipients = widget.chat.recepients();
    bool _isActive = _recipients.any((_d) => _d.wasRecentlyActive());
    String _lastSeen = _getLastSeenText(_recipients);

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.1),
      leadingWidth: 40,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Color(0xFF6C5CE7)),
        onPressed: () => _pageProvider.goBack(),
      ),
      title: InkWell(
        onTap: _showChatInfo,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Hero(
                tag: 'avatar_${widget.chat.uid}',
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF6C5CE7).withOpacity(0.2),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(widget.chat.imageURL()),
              backgroundColor: Color(0xFFF5F7FA),
            ),
                    ),
                    if (_isActive)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Color(0xFF00D9A5),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.chat.title(),
                      style: TextStyle(
                        color: Color(0xFF2D3436),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Row(
                      children: [
                        if (_isActive)
                          Container(
                            width: 6,
                            height: 6,
                            margin: EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: Color(0xFF00D9A5),
                              shape: BoxShape.circle,
                            ),
                          ),
                        Text(
                          _isActive ? 'Active now' : _lastSeen,
                          style: TextStyle(
                            color: _isActive ? Color(0xFF00D9A5) : Color(0xFF8E8E93),
                            fontSize: 12,
                            fontWeight: _isActive ? FontWeight.w600 : FontWeight.w400,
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
      actions: [
        _buildIconButton(Icons.videocam_rounded, () {}),
        _buildIconButton(Icons.call_rounded, () {}),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert_rounded, color: Color(0xFF6C5CE7)),
          color: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (value) {
            if (value == 'delete') _showDeleteDialog();
            else if (value == 'wallpaper') setState(() => _showBackgroundImage = !_showBackgroundImage);
          },
          itemBuilder: (context) => [
            _popupItem(Icons.person_rounded, 'View contact', 'view_contact'),
            _popupItem(Icons.search_rounded, 'Search messages', 'search'),
            _popupItem(Icons.volume_off_rounded, 'Mute notifications', 'mute'),
            _popupItem(_showBackgroundImage ? Icons.wallpaper : Icons.wallpaper_outlined,
                _showBackgroundImage ? 'Hide wallpaper' : 'Show wallpaper', 'wallpaper'),
            PopupMenuDivider(height: 1),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_rounded, color: Color(0xFFFF6B6B), size: 20),
                  SizedBox(width: 12),
                  Text('Delete chat', style: TextStyle(color: Color(0xFFFF6B6B))),
                ],
              ),
            ),
          ],
        ),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed) {
    return Container(
      margin: EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: Color(0xFF6C5CE7).withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Color(0xFF6C5CE7)),
        onPressed: onPressed,
      ),
    );
  }

  PopupMenuItem<String> _popupItem(IconData icon, String text, String value) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: Color(0xFF6C5CE7), size: 20),
          SizedBox(width: 12),
          Text(text, style: TextStyle(color: Color(0xFF2D3436))),
        ],
      ),
    );
  }

  Widget _messagesListView() {
    if (_pageProvider.messages != null) {
      if (_pageProvider.messages!.length != 0) {
        return Stack(
          children: [
            if (_showBackgroundImage)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.03,
                  child: Image.asset(
                    'assets/chat_background.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF6C5CE7).withOpacity(0.03),
                            Color(0xFFA29BFE).withOpacity(0.03),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ListView.builder(
              controller: _messagesListViewController,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              itemCount: _pageProvider.messages!.length,
              itemBuilder: (context, index) {
                ChatMessage msg = _pageProvider.messages![index];
                bool isOwn = msg.senderID == _auth.user.uid;
                bool showDate = index == 0 || !_isSameDay(msg.sentTime, _pageProvider.messages![index - 1].sentTime);
                return Column(
                  children: [
                    if (showDate) _buildDateSeparator(msg.sentTime),
                    _buildMessageBubble(msg, isOwn, index),
                  ],
                );
              },
            ),
          ],
        );
      } else {
        return _buildEmptyState();
      }
    }
    return Center(child: CircularProgressIndicator(color: Color(0xFF6C5CE7), strokeWidth: 3));
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Color(0xFF6C5CE7).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.waving_hand_rounded, size: 64, color: Color(0xFF6C5CE7)),
          ),
          SizedBox(height: 24),
          Text("Say Hi! 👋", style: TextStyle(color: Color(0xFF2D3436), fontSize: 26, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text("Start the conversation", style: TextStyle(color: Color(0xFF8E8E93), fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    String dateText;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) dateText = 'Today';
    else if (messageDate == yesterday) dateText = 'Yesterday';
    else dateText = DateFormat('MMMM dd, yyyy').format(date);

    return Container(
      margin: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Text(
            dateText,
            style: TextStyle(color: Color(0xFF6C5CE7), fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isOwnMessage, int index) {
    ChatUser sender = widget.chat.members.firstWhere(
      (m) => m.uid == message.senderID,
      orElse: () => ChatUser(uid: '', name: 'Unknown', email: '', imageURL: '', lastActive: DateTime.now()),
    );

    bool showAvatar = true;
    if (index < _pageProvider.messages!.length - 1) {
      if (_pageProvider.messages![index + 1].senderID == message.senderID) showAvatar = false;
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: isOwnMessage ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isOwnMessage) ...[
            showAvatar
                ? CircleAvatar(radius: 16, backgroundImage: NetworkImage(sender.imageURL), backgroundColor: Color(0xFFF5F7FA))
                : SizedBox(width: 32),
            SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: _deviceWidth * 0.75),
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isOwnMessage
                    ? LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFF7F6FEB)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                    : null,
                color: isOwnMessage ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(isOwnMessage ? 18 : 4),
                  bottomRight: Radius.circular(isOwnMessage ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isOwnMessage ? Color(0xFF6C5CE7).withOpacity(0.3) : Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.type == MessageType.TEXT)
                    Text(message.content,
                        style: TextStyle(color: isOwnMessage ? Colors.white : Color(0xFF2D3436), fontSize: 15, height: 1.4))
                  else
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(message.content, width: _deviceWidth * 0.6, fit: BoxFit.cover),
                    ),
                  SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat('HH:mm').format(message.sentTime),
                        style: TextStyle(
                          color: isOwnMessage ? Colors.white.withOpacity(0.8) : Color(0xFF8E8E93),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (isOwnMessage) ...[
                        SizedBox(width: 4),
                        Icon(Icons.done_all_rounded, size: 16, color: Color(0xFF00D9A5)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isOwnMessage) SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _sendMessageForm() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _isTyping ? Color(0xFF6C5CE7).withOpacity(0.3) : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(icon: Icon(Icons.emoji_emotions_rounded, color: Color(0xFF6C5CE7)), onPressed: () {}),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: TextStyle(color: Color.fromARGB(255, 251, 252, 252), fontSize: 15),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: "Type a message...",
                          hintStyle: TextStyle(color: Color.fromARGB(255, 246, 246, 247), fontSize: 15),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                    ),
                    IconButton(icon: Icon(Icons.attach_file_rounded, color: Color(0xFF6C5CE7)), onPressed: _showAttachmentOptions),
                    if (!_isTyping)
                      IconButton(
                        icon: Icon(Icons.camera_alt_rounded, color: Color(0xFF6C5CE7)),
                        onPressed: () => _pageProvider.sendImageMessage(),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 8),
            AnimatedBuilder(
              animation: _sendButtonController,
              builder: (context, child) => Transform.scale(
                scale: 0.9 + (_sendButtonController.value * 0.1),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFF6C5CE7), Color(0xFF7F6FEB)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Color(0xFF6C5CE7).withOpacity(0.4), blurRadius: 8, offset: Offset(0, 4))],
                  ),
                  child: IconButton(
                    icon: Icon(_isTyping ? Icons.send_rounded : Icons.mic_rounded, color: Colors.white, size: 22),
                    onPressed: () {
                      if (_isTyping) _sendMessage();
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      _pageProvider.message = _messageController.text;
      _pageProvider.sendTextMessage();
      _messageController.clear();
      setState(() => _isTyping = false);
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Color(0xFFDFE6E9), borderRadius: BorderRadius.circular(2)),
            ),
            SizedBox(height: 24),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _attachOption(Icons.photo_library_rounded, 'Gallery', Color(0xFF6C5CE7), () {
                    Navigator.pop(context);
                    _pageProvider.sendImageMessage();
                  }),
                  _attachOption(Icons.camera_alt_rounded, 'Camera', Color(0xFFFF6B6B), () {
                    Navigator.pop(context);
                    _pageProvider.sendImageMessage();
                  }),
                  _attachOption(Icons.insert_drive_file_rounded, 'Document', Color(0xFF00D9A5), () => Navigator.pop(context)),
                  _attachOption(Icons.location_on_rounded, 'Location', Color(0xFFFFA502), () => Navigator.pop(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attachOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color, size: 28),
          ),
          SizedBox(height: 8),
          Text(label, style: TextStyle(color: Color(0xFF2D3436), fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _getLastSeenText(List<ChatUser> recipients) {
    if (recipients.isEmpty) return '';
    final lastActive = recipients.first.lastActive;
    final difference = DateTime.now().difference(lastActive);
    if (difference.inMinutes < 1) return 'Active just now';
    if (difference.inMinutes < 60) return 'Active ${difference.inMinutes}m ago';
    if (difference.inHours < 24) return 'Active ${difference.inHours}h ago';
    return 'Active ${DateFormat('MMM dd').format(lastActive)}';
  }

  bool _isSameDay(DateTime d1, DateTime d2) => d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;

  void _showChatInfo() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Color(0xFFDFE6E9), borderRadius: BorderRadius.circular(2)),
            ),
            SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0xFF6C5CE7).withOpacity(0.3), blurRadius: 20, offset: Offset(0, 4))],
              ),
              child: CircleAvatar(radius: 50, backgroundImage: NetworkImage(widget.chat.imageURL())),
            ),
            SizedBox(height: 20),
            Text(widget.chat.title(),
                style: TextStyle(color: Color(0xFF2D3436), fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(widget.chat.members.first.email, style: TextStyle(color: Color(0xFF8E8E93), fontSize: 15)),
            SizedBox(height: 32),
            _infoOption(Icons.notifications_off_rounded, 'Mute notifications', Color(0xFF6C5CE7), () {}),
            _infoOption(Icons.wallpaper_rounded, 'Change wallpaper', Color(0xFF6C5CE7), () {}),
            Divider(height: 32, thickness: 1, color: Color(0xFFF5F7FA)),
            _infoOption(Icons.block_rounded, 'Block contact', Color(0xFFFF6B6B), () {}),
            _infoOption(Icons.report_rounded, 'Report contact', Color(0xFFFF6B6B), () {}),
          ],
        ),
      ),
    );
  }

  Widget _infoOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(label, style: TextStyle(color: Color(0xFF2D3436), fontSize: 16, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFFF6B6B)),
            SizedBox(width: 12),
            Text('Delete Chat', style: TextStyle(color: Color(0xFF2D3436), fontWeight: FontWeight.w600)),
          ],
        ),
        content: Text('All messages will be permanently deleted. This cannot be undone.',
            style: TextStyle(color: Color(0xFF636E72), fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
            child: Text('Cancel', style: TextStyle(color: Color(0xFF6C5CE7), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _pageProvider.deleteChat();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFF6B6B),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: Text('Delete', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}