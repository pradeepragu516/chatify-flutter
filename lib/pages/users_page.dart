import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get_it/get_it.dart';

import '../providers/authentication_provider.dart';
import '../providers/users_page_provider.dart';

import '../widgets/top_bar.dart';
import '../widgets/custom_input_fields.dart';
import '../widgets/custom_list_view_tiles.dart';
import '../widgets/rounded_button.dart';

import '../models/chat_user.dart';

class UsersPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _UsersPageState();
  }
}

class _UsersPageState extends State<UsersPage> with SingleTickerProviderStateMixin {
  late double _deviceHeight;
  late double _deviceWidth;

  late AuthenticationProvider _auth;
  late UsersPageProvider _pageProvider;
  late AnimationController _fabAnimationController;

  final TextEditingController _searchFieldTextEditingController = TextEditingController();
  
  String _selectedFilter = 'All';
  bool _isSearching = false;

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
    _searchFieldTextEditingController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    _auth = Provider.of<AuthenticationProvider>(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UsersPageProvider>(
          create: (_) => UsersPageProvider(_auth),
        ),
      ],
      child: _buildUI(),
    );
  }

  Widget _buildUI() {
    return Builder(builder: (BuildContext _context) {
      _pageProvider = _context.watch<UsersPageProvider>();
      return Scaffold(
        backgroundColor: Color(0xFFF5F7FA),
        appBar: _buildAppBar(),
        body: Column(
          children: [
            if (_isSearching) _buildSearchBar(),
            _buildFilterChips(),
            Expanded(child: _usersList()),
            _createChatButton(),
          ],
        ),
      );
    });
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.1),
      title: Text(
        'Find People',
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
                _searchFieldTextEditingController.clear();
                _pageProvider.getUsers(name: '');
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
            } else if (value == 'refresh') {
              _pageProvider.getUsers(name: _searchFieldTextEditingController.text);
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              value: 'refresh',
              child: Row(
                children: [
                  Icon(Icons.refresh, color: Color(0xFF6C5CE7), size: 20),
                  SizedBox(width: 12),
                  Text('Refresh', style: TextStyle(color: Color(0xFF2D3436))),
                ],
              ),
            ),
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
        controller: _searchFieldTextEditingController,
        style: TextStyle(color: Color(0xFF2D3436), fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search people...',
          hintStyle: TextStyle(color: Color(0xFF8E8E93), fontSize: 15),
          prefixIcon: Icon(Icons.search, color: Color(0xFF6C5CE7)),
          suffixIcon: _searchFieldTextEditingController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Color(0xFF8E8E93)),
                  onPressed: () {
                    setState(() {
                      _searchFieldTextEditingController.clear();
                      _pageProvider.getUsers(name: '');
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        onChanged: (value) {
          setState(() {});
          _pageProvider.getUsers(name: value);
        },
        onSubmitted: (value) {
          _pageProvider.getUsers(name: value);
          FocusScope.of(context).unfocus();
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Online', 'Recent', 'Selected'];
    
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
          
          // Show selected count badge
          int? badgeCount;
          if (filter == 'Selected' && _pageProvider.selectedUsers.isNotEmpty) {
            badgeCount = _pageProvider.selectedUsers.length;
          }
          
          return Padding(
            padding: EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Color(0xFF6C5CE7),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  if (badgeCount != null) ...[
                    SizedBox(width: 6),
                    Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$badgeCount',
                        style: TextStyle(
                          color: Color(0xFF6C5CE7),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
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

  Widget _usersList() {
    List<ChatUser>? _users = _pageProvider.users;

    // Apply filter
    if (_users != null && _selectedFilter != 'All') {
      _users = _users.where((user) {
        switch (_selectedFilter) {
          case 'Online':
            return user.wasRecentlyActive();
          case 'Recent':
            final difference = DateTime.now().difference(user.lastActive);
            return difference.inHours < 24;
          case 'Selected':
            return _pageProvider.selectedUsers.contains(user);
          default:
            return true;
        }
      }).toList();
    }

    return Container(
      color: Colors.transparent,
      child: (() {
        if (_users != null) {
          if (_users.length != 0) {
            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: _users.length,
              itemBuilder: (BuildContext _context, int _index) {
                return _buildUserTile(_users![_index]);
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

  Widget _buildUserTile(ChatUser user) {
    bool isSelected = _pageProvider.selectedUsers.contains(user);
    bool isActive = user.wasRecentlyActive();

    return Container(
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? Color(0xFF6C5CE7) : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected 
                ? Color(0xFF6C5CE7).withOpacity(0.2)
                : Colors.black.withOpacity(0.04),
            blurRadius: isSelected ? 12 : 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _pageProvider.updateSelectedUsers(user);
            });
          },
          onLongPress: () {
            _showUserDetails(user);
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Stack(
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
                        radius: 28,
                        backgroundImage: NetworkImage(user.imageURL),
                        backgroundColor: Color(0xFFF5F7FA),
                      ),
                    ),
                    if (isActive)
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
                    if (isSelected)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Color(0xFF6C5CE7).withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 28,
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
                      Text(
                        user.name,
                        style: TextStyle(
                          color: Color(0xFF2D3436),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          if (isActive) ...[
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
                              'Active now',
                              style: TextStyle(
                                color: Color(0xFF00D9A5),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ] else
                            Text(
                              'Last active: ${user.lastDayActive()}',
                              style: TextStyle(
                                color: Color(0xFF8E8E93),
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF6C5CE7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 20,
                    ),
                  )
                else
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF6C5CE7).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add,
                      color: Color(0xFF6C5CE7),
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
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
              Icons.people_outline_rounded,
              size: 64,
              color: Color(0xFF6C5CE7),
            ),
          ),
          SizedBox(height: 24),
          Text(
            _searchFieldTextEditingController.text.isNotEmpty
                ? "No users found"
                : "No users available",
            style: TextStyle(
              color: Color(0xFF2D3436),
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _searchFieldTextEditingController.text.isNotEmpty
                ? "Try a different search term"
                : "Check back later",
            style: TextStyle(
              color: Color(0xFF8E8E93),
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _createChatButton() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      height: _pageProvider.selectedUsers.isNotEmpty ? 80 : 0,
      child: _pageProvider.selectedUsers.isNotEmpty
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: ElevatedButton(
                  onPressed: () {
                    _fabAnimationController.forward().then((_) {
                      _fabAnimationController.reverse();
                    });
                    _pageProvider.createChat();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF6C5CE7),
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shadowColor: Color(0xFF6C5CE7).withOpacity(0.4),
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _pageProvider.selectedUsers.length == 1
                            ? Icons.chat_rounded
                            : Icons.group_rounded,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Text(
                        _pageProvider.selectedUsers.length == 1
                            ? "Chat with ${_pageProvider.selectedUsers.first.name}"
                            : "Create Group (${_pageProvider.selectedUsers.length} people)",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : SizedBox.shrink(),
    );
  }

  void _showUserDetails(ChatUser user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(24),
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
              SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF6C5CE7).withOpacity(0.3),
                      blurRadius: 20,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage(user.imageURL),
                ),
              ),
              SizedBox(height: 20),
              Text(
                user.name,
                style: TextStyle(
                  color: Color(0xFF2D3436),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                user.email,
                style: TextStyle(
                  color: Color(0xFF8E8E93),
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Color(0xFF6C5CE7).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      user.wasRecentlyActive()
                          ? Icons.circle
                          : Icons.access_time_rounded,
                      color: user.wasRecentlyActive()
                          ? Color(0xFF00D9A5)
                          : Color(0xFF8E8E93),
                      size: 16,
                    ),
                    SizedBox(width: 8),
                    Text(
                      user.wasRecentlyActive()
                          ? 'Active now'
                          : 'Last active: ${user.lastDayActive()}',
                      style: TextStyle(
                        color: Color(0xFF2D3436),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pageProvider.updateSelectedUsers(user);
                        if (_pageProvider.selectedUsers.contains(user)) {
                          _pageProvider.createChat();
                        }
                      },
                      icon: Icon(Icons.chat_rounded),
                      label: Text('Start Chat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF6C5CE7),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _pageProvider.updateSelectedUsers(user);
                      },
                      icon: Icon(
                        _pageProvider.selectedUsers.contains(user)
                            ? Icons.remove_circle_outline
                            : Icons.add_circle_outline,
                      ),
                      label: Text(
                        _pageProvider.selectedUsers.contains(user)
                            ? 'Remove'
                            : 'Select',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFF6C5CE7),
                        padding: EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Color(0xFF6C5CE7), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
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
}