// Chat Screen (Individual Conversation)
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:image_picker/image_picker';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../config.dart';
import '../models/models.dart';
import '../services/push_service.dart';
import '../services/firestore_service.dart';
import '../services/auth.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
  });

  final String conversationId;

  static Route build({required String conversationId}) {
    return MaterialPageRoute(
      builder: (context) => ChatScreen(conversationId: conversationId),
    );
  }

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  String? conversationId;
  String? myUserId;
  String? otherUserId;
  String? otherUserName;

  late final FirestoreService firestoreService;
  late final FirebaseAuthProvider authProvider;
  
  ScrollController _scrollController = ScrollController();
  late List<Message> _messages;

  bool _isLoading = true;
  bool _hasUnreadMessages = false;

  @override
  void initState() {
    super.initState();
    conversationId = widget.conversationId;
    
    initFirestore();
    initPushNotification();
    loadUserData();
  }

  Future<void> initFirestore() async {
    firestoreService = FirestoreService();
  }

  Future<void> loadUserData() async {
    final userState = authProvider?._authState;
    myUserId = userState?.userId;
    otherUserName = userState?.displayName;
  }

  Future<void> initPushNotification() async {
    // Initialize Firebase Cloud Messaging
    AndroidFirebaseMessaging? androidFirebaseMessaging;
    // TODO: Add your FCM implementation here based on your firebase config
    // Initialize FCM token and store in firebase
  }

  StreamSubscription? _pushSubscription;

  @override
  void dispose() {
    _pushSubscription?.cancel();
    super.dispose();
  }

  Future<void> loadMessages() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fetchedMessages =
      await firestoreService.getMessagesForConversation(
        conversationId: conversationId!,
        userId: myUserId!,
        otherUserId: otherUserId!,
        limit: 50,
        orderByTime: true,
        readUntil: DateTime.now().subtractSeconds(1),
      );

      setState(() {
        _messages = fetchedMessages;
      });

      if (fetchedMessages.length > 0 && fetchedMessages[0].isRead) {
        // Mark all messages as read
      if (fetchedMessages.length > 0 && fetchedMessages[0].isRead) {
        // Mark all messages as read
        await firestoreService.updateMessageStatus(
          messageId: fetchedMessages[0].id,
          isRead: true,
        );
    }
  }

  Widget _buildTextMessage(Message message) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      decoration: BoxDecoration(
        color: message.senderId == myUserId!! 
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: message.senderId == myUserId!!
              ? const Radius.circular(18)
              : const Radius.circular(0),
          topRight: message.senderId == myUserId!!
              ? const Radius.circular(18)
              : const Radius.circular(0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Text(
          message.content,
          style: TextStyle(
            color: message.senderId == myUserId!!
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onTertiaryContainer,
            fontSize: 14,
            height: 1.3,
          ),
        ),
      ),
    );
  }

  Widget _buildImageMessage(Message message) {
    if (message.imageUrl!.isEmpty) return const SizedBox();

    return Expanded(
      child: GestureDetector(
        onTap: () {
          _showImagePicker(message.imageUrl);
        },
        child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: (message.senderId == myUserId!! 
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.tertiaryContainer).withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              message.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
              errorBuilder: (context, error, _) {
                return Center(
                  child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAudioMessage(Message message) {
    // Placeholder for audio message
    // TODO: Implement actual audio playback with recording button
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(25),
      ),
      child: const Center(
        child: Icon(Icons.record_voice_over, size: 18),
      ),
    );
  }

  Widget _buildDocumentMessage(Message message) {
    // Placeholder for document message
    // TODO: Implement actual document preview/download
    return GestureDetector(
      onTap: () {
        // TODO: Download and open document
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Document: ${message.fileName}')),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                message.fileName?.contains('.pdf') == true
                    ? Icons.description
                    : Icons.insert_drive_file,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                message.fileName ?? 'attachment',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAudioMessageWidget(Message message) {
    // Build audio player UI
    return GestureDetector(
      onTapDown: (_) {
        _isRecording = true;
      },
      onTapUp: (_) {
        _isRecording = false;
        // TODO: Save and send recorded audio
      },
      onLongPress: () {
        _showAudioOptions();
      },
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _isRecording ? 65 : 50,
            height: _isRecording ? 65 : 50,
            decoration: BoxDecoration(
              color: _isRecording
                  ? theme.colorScheme.error
                  : theme.colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: _isRecording
                  ? Icon(
                      Icons.mic,
                      color: _isRecording
                          ? theme.colorScheme.onError
                          : theme.colorScheme.onTertiaryContainer,
                      size: 22,
                    )
                  : Icon(Icons.send, size: 18),
            ),
          ),
          if (!_isRecording)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 26,
                  minHeight: 14,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    _parseDuration(message.durationInMs),
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
    } catch (e) {
      print('Error loading messages: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> sendMessage(Message message) async {
    try {
      await firestoreService.createMessage(
        message: message,
        myUserId: myUserId!,
      );

      await firestoreService.updateMessageStatus(
        messageId: message.id,
        isRead: true,
        isDelivered: true,
      );

      // Update last message in conversation
      await firestoreService.updateLastMessageInConversation(
        conversationId: conversationId!,
        messageId: message.id,
      );

      // Mark messages as read
      await firestoreService.markMessagesAsRead(
        conversationId: conversationId,
        userId: myUserId!,
      );

      // TODO: Trigger push notification to recipient
    } catch (e) {
      print('Error sending message: $e');
      await firestoreService.markMessagesAsRead(
        conversationId: conversationId,
        userId: myUserId!,
      );
    }
  }

  Future<void> handleBackKeyPress() async {
    if (_hasUnreadMessages) {
      await firestoreService.markMessagesAsRead(
        conversationId: conversationId!,
        userId: myUserId!,
        recipientId: myUserId, // mark as read for this user
      );
    }
    
    if (Platform.isIOS) return; // No back button on iOS
    // Navigate to previous screen would go here
  }

  @override
  Widget build(BuildContext context) {
    final theme = FirebaseProvider.of(context)!?.theme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primarySurface,
        title: Row(
          children: [
            _buildOtherUserAvatar(
              otherUserName ?? 'U',
              width: 42,
              height: 42,
              userAvatarImageUrl: otherUserAvatarImageUrl, // TODO: Add this when implementing avatar
            ),
          ),
            const SizedBox(width: 12),
            Text(
              otherUserName ?? 'Unknown',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              _showConversationOptions();
              // TODO: Implement conversation options menu
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Message list
          FutureBuilder<List<Message>>(
            future: _messages,
            initialData: const [],
            builder: (context, snapshot) {
              if (_isLoading && snapshot.data?.isEmpty ?? false) {
                return _buildNoMessagesView(theme);
              }

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                addAutomaticKeepAlives: true,
                addEndRepaintBarrier: false,
                addRepaintBarriers: false,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final now = DateTime.now();
                  final message = _messages[index];
                  final lastMessage = index > 0 
                      ? _messages[index - 1]
                      : null;
                  
                  final nextMessage = index < _messages.length - 1
                      ? _messages[index + 1]
                      : null;

                  // Check if should group messages
                  bool shouldGroup = false;
                  if (lastMessage != null && 
                      message.senderId == lastMessage.senderId &&
                      message.type == lastMessage.type &&
                      message.type != MessageType.document) {
                    shouldGroup = true;
                  }

                  // Check if there's a time gap (> 30 seconds)
                  final timeDifference = 
                  message.sentAt.difference(lastMessage?.sentAt ?? message.sentAt);
                  if (timeDifference.inSeconds > 30) {
                    shouldGroup = false;
                  }

                  // Don't show duplicate messages
                  if (shouldGroup && lastMessage!.id != message.id) {
                    final timeStr = _getRelativeTimeString(
                      message.sentAt,
                      now: now,
                    );
                    return SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Align(
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.tertiaryContainer.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.access_time, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  timeStr,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onTertiaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  if (!shouldGroup) {
                    return const SizedBox(height: 8);
                  }

                  return _buildMessageTile(
                    message: message,
                    otherUserId: otherUserId!,
                    theme: theme,
                    messageList: _messages,
                    index: index,
                  );
                },
              );
            },
          ),

          // Loading indicator
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),

          // Back button for Android
          if (Platform.isAndroid)
            Positioned(
              top: 56,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: handleBackKeyPress,
                iconSize: 24,
              ),
            ),
        ],
      ),
      // Bottom input bar
      bottomSheet: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Emoji button
              IconButton(
                icon: const Icon(Icons.emoji_emotions),
                onPressed: () {
                  _showEmojiPicker();
                },
            iconSize: 20,
            padding: const EdgeInsets.all(6),
            splashRadius: 24,
              ),

              // Text input
              Expanded(
                child: TextField(
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onPrimarySurface,
                    height: 1.2,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type a message',
                    hintStyle: theme.textTheme.bodyMedium,
                    filled: true,
                    fillColor: widget.theme.primarySurface.withOpacity(0.5),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    suffixIcon: PopupMenuButton(
                      offset: const Offset(0, -100),
                      itemBuilder: (context) => const [
                        _PopupMenuMenu(
                          icon: Icons.attach_file,
                          label: 'Attach file',
                        ),
                        _PopupMenuMenu(
                          icon: Icons.link,
                          label: 'Link',
                        ),
                        _PopupMenuMenu(
                          icon: Icons.image,
                          label: 'Image',
                        ),
                      ],
                    ),
                  ),
                  onSubmitted: (value) async {
                    await handleSendMessage(value.trim());
                  },
                  onEditingComplete: () {
                    final controller = findFocus();
                    if (controller.hasFocus) {
                      controller.unfocus();
                    }
                  },
                ),
              ),

              // Send button
              IconButton(
                icon: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiary,
                    shape: BoxShape.circle,
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.send, size: 14),
                  ),
                ),
                onPressed: () {
                  final controller =
                  FindFocus(node).firstWhereOrNull());
                  final value = controller?.text;
                  if (value?.trim().isNotEmpty ?? false) {
                    handleSendMessage(value!.trim());
                    controller.clear();
                  } else {
                    _showSendButtonError(
                      'Please enter a message',
                    );
                  }
                },
              ),

              // Voice message button
              IconButton(
                icon: const Icon(Icons.automate, size: 24),
                onPressed: _isRecording,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageTile({
    required Message message,
    required String otherUserId,
    required FirebaseThemeData theme,
    required List<Message> messageList,
    required int index,
  }) {
    if (message.senderId == myUserId) {
      // Show my message on the right
      return Positioned(
        right: 8,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              if (message.imageUrl != null)
                _buildImageMessage(message),
              if (message.type == MessageType.audio)
                _buildAudioMessage(message),
              if (message.documentUrl != null)
                _buildDocumentMessage(message),
              if (message.type != MessageType.audio && message.documentUrl == null)
                _buildTextMessage(message),
            ],
          ),
        ),
      );
    } else {
      // Show other user's message on the left
      return Positioned(
        left: 8,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              if (message.recipientId == myUserId)
                Padding(
                  padding: const EdgeInsets.only(left: 22),
                  child: FadeTransition(
                    child: Builder(
                      builder: (bn) {
                        // TODO: Add user avatar
                      },
                    ),
                  ),
                ),

              if (message.imageUrl != null)
                _buildImageMessage(message),
              if (message.type == MessageType.audio)
                _buildAudioMessage(message),
              if (message.documentUrl != null)
                _buildDocumentMessage(message),
              if (message.type != MessageType.audio && message.documentUrl == null)
                _buildTextMessage(message),
            ],
          ),
        ),
      );
    }
  }