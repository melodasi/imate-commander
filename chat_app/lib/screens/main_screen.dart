// Main Screen (Home)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../models/models.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  static Route build(BuildContext context) {
    return MaterialPageRoute(
      builder: (context) => const MainScreen(),
    );
  }

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  DateTime _lastActive = DateTime.now();
  
  static const List<BottomNavigationBarItem> _navigationItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.chat_bubble_outline),
      activeIcon: Icon(Icons.chat_bubble),
      label: 'Chats',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.people_outline),
      activeIcon: Icon(Icons.people),
      label: 'Contacts',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.emoji_emotions_outlined),
      activeIcon: Icon(Icons.emoji_emotions),
      label: 'Status',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.attach_file_outlined),
      activeIcon: Icon(Icons.attach_file),
      label: 'Calls',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.settings_outlined),
      activeIcon: Icon(Icons.settings),
      label: 'Menu',
    ),
  ];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // TODO: Check if user is logged in
      // If not, navigate to login
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = FirebaseProvider.of(context)!?.theme;
    final authProvider = FirebaseProvider.of(context)!?.authProvider;
    
    // Get logged in user
    final userState = authProvider?._authState;
    final userId = userState?.userId;
    final displayName = userState?.displayName;

    if (displayName == null) {
      // Show login screen
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: 80,
                color: theme.iconColor,
              ),
              const SizedBox(height: 24),
              Text(
                'Imate Chat',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Sign in to continue',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.textTheme.labelLarge?.color,
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                ),
                child: Text(
                  'Sign In',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  theme.scaffoldBackgroundColor,
                  theme.colorScheme.primaryContainer.withOpacity(0.1),
                ],
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Chats',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                InkWell(
                  onTap: () {
                    // TODO: Search functionality
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search,
                          size: 16,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Search',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Conversation List
          LayoutBuilder(
            builder: (context, constraints) {
              double totalHeight = constraints.maxHeight;
              double headerHeight = 60;
              double listStart = totalHeight - headerHeight - 50;
              double listEnd = totalHeight - headerHeight;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: constraints.maxHeight,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 400,
                        maxHeight: constraints.maxHeight,
                      ),
                      child: Stack(
                        children: [
                          if (userId != null)
                            _buildConversationList(
                              userId: userId,
                              theme: theme,
                            ),

                          SizedBox(
                            width: constraints.maxWidth,
                            height: listEnd - listStart,
                            child: Container(
                              color: theme.scaffoldBackgroundColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Navigation
                  Positioned(
                    top: listStart - 50,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: BottomNavigationBar(
                        backgroundColor: theme.colorScheme.surface,
                        selectedItemColor: theme.colorScheme.primary,
                        unselectedItemColor: theme.textTheme.bodyMedium?.color,
                        type: BottomNavigationBarType.fixed,
                        items: _navigationItems,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConversationList({
    required String userId,
    required FirebaseThemeData theme,
  }) {
    final firestoreService = FirestoreService();

    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = 60;
        double availableHeight = constraints.maxHeight - headerHeight;
        int maxItems = (availableHeight / 70).floor();
        maxItems = max(5, min(maxItems, 10));

        return _ConversationListWidget(
          userId: userId,
          theme: theme,
            maxItems: maxItems,
        );
      },
    );
  }
}

class _ConversationListWidget extends StatefulWidget {
  const _ConversationListWidget({
    required this.userId,
    required this.theme,
    this.maxItems = 10,
});

  // TODO: Add more params

  final String userId;
  final FirebaseThemeData theme;
  final int maxItems;

  @override
  State<_ConversationListWidget> createState() => _ConversationListWidgetState();
}

class _ConversationListWidgetState extends State<_ConversationListWidget> {
  Future<List<Conversation>>? _conversationsFuture;
  
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  @override
  void didUpdateWidget(_ConversationListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _loadConversations();
    }
  }

  void _handleScrollEnd() {
    // Refresh conversations
    // TODO: Add pagination logic
  }

  Future<void> _loadConversations() async {
    setState(() {
      _conversationsFuture = null;
    });

    try {
      final conversations = await firestoreService.getConversations(
        userId: widget.userId,
        limit: widget.maxItems,
        includeMyLastMessages: true,
      );

      setState(() {
        _conversationsFuture = conversations;
      });
    } catch (e) {
      _showErrorSnackBar(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      addAutomaticKeepAlives: true,
      addEndRepaintBarrier: false,
      addRepaintBarriers: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _conversationsFuture?.length ?? 0,
      itemBuilder: (context, index) {
        final conversation = _conversationsFuture?[index];
        if (conversation == null) return const SizedBox();

        final isPinned = conversation.id.startsWith('pinned');
        if (isPinned && index > 0) {
          return const SizedBox(height: 1);
        }

        return Dismissible(
          key: Key(conversation.id),
          direction: DismissDirection.startToEnd,
          onDismissed: (direction) async {
            if (!isPinned) {
              // Move to archive
              await firestoreService.archiveConversation(
                conversationId: conversation.id,
                userId: widget.userId,
              );

              setState(() {
                _conversationsFuture?.removeAt(index);
              });
            }
          },
          background: Container(
            color: widget.theme.colorScheme.secondary,
            alignment: Alignment.center,
            child: const Icon(Icons.restore, color: Colors.white),
          ),
          confirmDismiss: (background) async {
            if (isPinned) return false;
            
            final confirmed = await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Archive Conversation'),
                content: Text('Are you sure you want to archive this conversation?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('No'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Yes, Archive'),
                  ),
                ],
              ),
            );
            return confirmed ?? false;
          },
          child: Container(
            height: 70,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: isPinned
                  ? widget.theme.colorScheme.secondaryContainer.withOpacity(0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _buildConversationTile(conversation),
          ),
        );
      },
    );
  }

  Widget _buildConversationTile(Conversation conversation) {
    return InkWell(
      onTap: () {
        // Navigate to chat screen
        Navigator.pushNamed(
          context,
          '/chat',
          arguments: {'conversationId': conversation.id},
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              _buildAvatar(
                conversation,
                width: 56,
                height: 56,
                hasBorder: true,
                isSquare: false,
              ),

              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    conversation.otherUserName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: conversation.conversationType == 'group'
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: widget.theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  subtitle: conversation.conversationType == 'group'
                      ? Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: List.generate(
                            widget.theme.avatarSizes!.defaultSize!.width!,
                            (index) => Icon(
                              Icons.person,
                              size: 12,
                              color: theme.textTheme.labelSmall?.color,
                            ),
                          ),
                        )
                      : null,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _getTimeSince(conversation.lastUpdated),
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.theme.textTheme.labelSmall?.color,
                        ),
                      ),
                      if (conversation.lastMessageId != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Icon(
                            _getMessageIconFromLastMessageId(
                              conversation.lastMessageId!,
                            ),
                            size: 16,
                            color: widget.theme.textTheme.labelMedium?.color,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Message preview
          if (conversation.lastMessageId != null) ...[
            Container(
              margin: const EdgeInsets.only(top: 6),
              child: _buildLastMessagePreview(conversation.lastMessageId),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  Widget _buildLastMessagePreview(String lastMessageId) {
    final firestoreService = FirestoreService();

    return FutureBuilder<Message>(
      future: firestoreService.getMessageById(
        messageId: lastMessageId,
        userId: widget.userId,
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final message = snapshot.data;

        if (message == null) return const SizedBox.shrink();

        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: message.senderId == widget.userId
                    ? widget.theme.colorScheme.primaryContainer
                    : widget.theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.only(
                  bottomLeft: const Radius.circular(8),
                  bottomRight: const Radius.circular(8),
                  topRight: const Radius.circular(16),
                ),
              ),
              child: Text(
                message.content,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: message.senderId == widget.userId
                      ? widget.theme.colorScheme.onPrimaryContainer
                      : widget.theme.colorScheme.onSecondaryContainer,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAvatar(
    Conversation conversation, {
    double? width,
    double? height,
    bool hasBorder = false,
    bool isSquare = false,
  }) {
    final userData = _getUserData(conversation.otherUserId);

    return Stack(
      children: [
        CircleAvatar(
          backgroundColor: widget.theme.colorScheme.secondary,
          radius: (width ?? 56) / 2,
          child: userData != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(
                    isSquare ? (width ?? 56) / 2 : (width ?? 56) / 2,
                  ),
                  child: Container(
                    width: width,
                    height: height,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        isSquare ? (width ?? 56) / 2 : (width ?? 56) / 2,
                      ),
                      image: DecorationImage(
                        image: networkImageToNetworkAvatar(
                          userData.profilePhotoUrl,
                          width: width ?? 56,
                          height: height ?? 56,
                        ),
                        scaleMode: ScaleMode.fit,
                      ),
                    ),
                  ),
                )
              : ClipOval(
                  child: Container(
                    width: width,
                    height: height,
                    color: widget.theme.colorScheme.primary,
                    alignment: Alignment.center,
                    child: Text(
                      (userData?.displayName ?? conversation.otherUserName)
                          .substring(0, 1),
                          style: TextStyle(
                          color: widget.theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: isSquare ? 16 : 16,
                        ),
                      ),
                    ),
                  ),
                ),
        ),

        // User status
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: widget.theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  UserData? _getUserData(String userId) {
    // Fetch from Firestore
    // TODO: Implement
    return null;
  }

  String _getTimeSince(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'Just now';
    }
  }

  IconData _getMessageIconFromLastMessageId(String messageId) {
    // Parse message type from the last 2 characters of the message ID
    final type = messageId.substring(messageId.length - 3);


    return switch (type) {
      'txt' => Icons.message,
      _ => Icons.message_alt,
    };
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}