import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get_it/get_it.dart';

import '../providers/authentication_provider.dart';
import '../providers/chats_page_provider.dart';

import '../services/navigation_service.dart';

import '../widgets/custom_list_view_tiles.dart';

import '../pages/chat_page.dart';

import '../models/chat.dart';
import '../models/chat_user.dart';
import '../models/chat_message.dart';

class ChatsPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ChatsPageState();
  }
}

class _ChatsPageState extends State<ChatsPage> with SingleTickerProviderStateMixin {
  late double _deviceHeight;
  late double _deviceWidth;

  late AuthenticationProvider _auth;
  late NavigationService _navigation;
  late ChatsPageProvider _pageProvider;

  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _showBackgroundImage = false; // Toggle for background image
  String _selectedFilter = 'All'; // Filter option
  late AnimationController _fabAnimationController;

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    _auth = Provider.of<AuthenticationProvider>(context);
    _navigation = GetIt.instance.get<NavigationService>();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ChatsPageProvider>(
          create: (_) => ChatsPageProvider(_auth),
        ),
      ],
      child: Builder(
        builder: (BuildContext context) => _buildUI(context),
      ),
    );
  }

  Widget _buildUI(BuildContext context) {
    _pageProvider = context.watch<ChatsPageProvider>();
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          // Background image (optional)
          if (_showBackgroundImage)
            Positioned.fill(
              child: Opacity(
                opacity: 0.05,
                child: Image.asset(
                  'assets/images/chat_background.png', // Add your background image
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF6C5CE7).withOpacity(0.05),
                            Color(0xFFA29BFE).withOpacity(0.05),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          // Main content
          Column(
            children: [
              if (_isSearching) _buildSearchBar(),
              _buildFilterChips(),
              Expanded(child: _chatsList()),
            ],
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.1),
      title: Text(
        'Messages',
        style: TextStyle(
          color: Color(0xFF2D3436),
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _isSearching ? Icons.close : Icons.search,
            color: Color(0xFF6C5CE7),
          ),
          onPressed: () {
            setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) {
                _searchController.clear();
              }
            });
          },
        ),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: Color(0xFF6C5CE7)),
          color: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) {
            if (value == 'logout') {
              _showLogoutDialog();
            } else if (value == 'background') {
              setState(() {
                _showBackgroundImage = !_showBackgroundImage;
              });
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              value: 'new_group',
              child: Row(
                children: [
                  Icon(Icons.group_add, color: Color(0xFF6C5CE7), size: 20),
                  SizedBox(width: 12),
                  Text('New group', style: TextStyle(color: Color(0xFF2D3436))),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'background',
              child: Row(
                children: [
                  Icon(
                    _showBackgroundImage ? Icons.wallpaper : Icons.wallpaper_outlined,
                    color: Color(0xFF6C5CE7),
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Text(
                    _showBackgroundImage ? 'Hide Background' : 'Show Background',
                    style: TextStyle(color: Color(0xFF2D3436)),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'settings',
              child: Row(
                children: [
                  Icon(Icons.settings, color: Color(0xFF6C5CE7), size: 20),
                  SizedBox(width: 12),
                  Text('Settings', style: TextStyle(color: Color(0xFF2D3436))),
                ],
              ),
            ),
            PopupMenuDivider(height: 1),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: Color(0xFFFF6B6B), size: 20),
                  SizedBox(width: 12),
                  Text('Logout', style: TextStyle(color: Color(0xFFFF6B6B))),
                ],
              ),
            ),
          ],
        ),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(color: Color(0xFF2D3436), fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search conversations...',
          hintStyle: TextStyle(color: Color(0xFF8E8E93), fontSize: 15),
          prefixIcon: Icon(Icons.search, color: Color(0xFF6C5CE7)),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Color(0xFF8E8E93)),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        onChanged: (value) {
          setState(() {});
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Unread', 'Groups', 'Active'];
    
    return Container(
      height: 50,
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          
          return Padding(
            padding: EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? Colors.white : Color(0xFF6C5CE7),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              backgroundColor: Colors.white,
              selectedColor: Color(0xFF6C5CE7),
              checkmarkColor: Colors.white,
              elevation: isSelected ? 4 : 0,
              shadowColor: Color(0xFF6C5CE7).withOpacity(0.3),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? Color(0xFF6C5CE7) : Color(0xFF6C5CE7).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              onSelected: (bool selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),
          );
        },
      ),
    );
  }

  Widget _chatsList() {
    List<Chat>? _chats = _pageProvider.chats;

    // Filter chats based on search
    if (_chats != null && _searchController.text.isNotEmpty) {
      _chats = _chats.where((chat) {
        return chat.title().toLowerCase().contains(_searchController.text.toLowerCase());
      }).toList();
    }

    // Apply filter
    if (_chats != null && _selectedFilter != 'All') {
      _chats = _chats.where((chat) {
        switch (_selectedFilter) {
          case 'Unread':
            return chat.activity; // Assuming activity indicates unread
          case 'Groups':
            return chat.recepients().length > 1;
          case 'Active':
            return chat.recepients().any((user) => user.wasRecentlyActive());
          default:
            return true;
        }
      }).toList();
    }

    return Container(
      color: Colors.transparent,
      child: (() {
        if (_chats != null) {
          if (_chats.length != 0) {
            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: _chats.length,
              itemBuilder: (BuildContext _context, int _index) {
                return _chatTile(_chats![_index]);
              },
            );
          } else {
            return _buildEmptyState();
          }
        } else {
          return Center(
            child: CircularProgressIndicator(
              color: Color(0xFF6C5CE7),
              strokeWidth: 3,
            ),
          );
        }
      })(),
    );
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
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 64,
              color: Color(0xFF6C5CE7),
            ),
          ),
          SizedBox(height: 24),
          Text(
            _searchController.text.isNotEmpty ? "No chats found" : "No messages yet",
            style: TextStyle(
              color: Color(0xFF2D3436),
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _searchController.text.isNotEmpty
                ? "Try a different search term"
                : "Start a conversation with someone",
            style: TextStyle(
              color: Color(0xFF8E8E93),
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chatTile(Chat _chat) {
    List<ChatUser> _recepients = _chat.recepients();
    bool _isActive = _recepients.any((_d) => _d.wasRecentlyActive());
    String _subTitleText = "";
    IconData? _messageIcon;

    if (_chat.messages.isNotEmpty) {
      if (_chat.messages.first.type != MessageType.TEXT) {
        _subTitleText = "Photo";
        _messageIcon = Icons.camera_alt_rounded;
      } else {
        _subTitleText = _chat.messages.first.content;
      }
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _navigation.navigateToPage(ChatPage(chat: _chat));
          },
          onLongPress: () {
            _showChatOptions(_chat);
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Stack(
                  children: [
                    Hero(
                      tag: 'avatar_${_chat.uid}',
                      child: Container(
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
                          radius: 28,
                          backgroundImage: NetworkImage(_chat.imageURL()),
                          backgroundColor: Color(0xFFF5F7FA),
                        ),
                      ),
                    ),
                    if (_isActive)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Color(0xFF00D9A5),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _chat.title(),
                              style: TextStyle(
                                color: Color(0xFF2D3436),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8),
                          if (_chat.messages.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _chat.activity
                                    ? Color(0xFF6C5CE7).withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _formatTime(_chat.messages.first.sentTime),
                                style: TextStyle(
                                  color: _chat.activity
                                      ? Color(0xFF6C5CE7)
                                      : Color(0xFF8E8E93),
                                  fontSize: 12,
                                  fontWeight: _chat.activity ? FontWeight.w600 : FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          if (_messageIcon != null)
                            Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(
                                _messageIcon,
                                size: 16,
                                color: Color(0xFF6C5CE7),
                              ),
                            ),
                          Expanded(
                            child: _chat.activity
                                ? Row(
                                    children: [
                                      SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            Color(0xFF6C5CE7),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'typing...',
                                        style: TextStyle(
                                          color: Color(0xFF6C5CE7),
                                          fontSize: 14,
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    _subTitleText,
                                    style: TextStyle(
                                      color: Color(0xFF8E8E93),
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                          ),
                          if (_chat.activity)
                            Container(
                              margin: EdgeInsets.only(left: 8),
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Color(0xFF6C5CE7),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '1',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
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
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () {
        // Navigate to contacts/users page
        _fabAnimationController.forward().then((_) {
          _fabAnimationController.reverse();
        });
      },
      backgroundColor: Color(0xFF6C5CE7),
      elevation: 8,
      child: AnimatedBuilder(
        animation: _fabAnimationController,
        builder: (context, child) {
          return Transform.rotate(
            angle: _fabAnimationController.value * 0.5,
            child: Icon(Icons.edit_rounded, color: Colors.white, size: 26),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      // Today - show time
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // Within a week - show day name
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[dateTime.weekday - 1];
    } else {
      // Older - show date
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: Color(0xFFFF6B6B)),
              SizedBox(width: 12),
              Text(
                'Logout',
                style: TextStyle(
                  color: Color(0xFF2D3436),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: Color(0xFF636E72), fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF6C5CE7),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _auth.logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFF6B6B),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showChatOptions(Chat chat) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Color(0xFFDFE6E9),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),
              _buildBottomSheetOption(
                icon: Icons.push_pin_outlined,
                label: 'Pin conversation',
                onTap: () {
                  Navigator.pop(context);
                  // Implement pin functionality
                },
              ),
              _buildBottomSheetOption(
                icon: Icons.mark_chat_read_outlined,
                label: 'Mark as read',
                onTap: () {
                  Navigator.pop(context);
                  // Implement mark as read functionality
                },
              ),
              _buildBottomSheetOption(
                icon: Icons.archive_outlined,
                label: 'Archive conversation',
                onTap: () {
                  Navigator.pop(context);
                  // Implement archive functionality
                },
              ),
              _buildBottomSheetOption(
                icon: Icons.volume_off_outlined,
                label: 'Mute notifications',
                onTap: () {
                  Navigator.pop(context);
                  // Implement mute functionality
                },
              ),
              Divider(height: 1, thickness: 1, color: Color(0xFFF5F7FA)),
              _buildBottomSheetOption(
                icon: Icons.delete_outline_rounded,
                label: 'Delete conversation',
                color: Color(0xFFFF6B6B),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(chat);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (color ?? Color(0xFF6C5CE7)).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: color ?? Color(0xFF6C5CE7),
          size: 22,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: color ?? Color(0xFF2D3436),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  void _showDeleteConfirmation(Chat chat) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFFF6B6B)),
              SizedBox(width: 12),
              Text(
                'Delete Chat',
                style: TextStyle(
                  color: Color(0xFF2D3436),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Text(
            'This conversation will be permanently deleted. This action cannot be undone.',
            style: TextStyle(color: Color(0xFF636E72), fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF6C5CE7),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Implement delete functionality
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFF6B6B),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                'Delete',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}