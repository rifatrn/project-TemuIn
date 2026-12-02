import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ui.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/photo_picker.dart';
import '../../data/data_store.dart';
import '../../data/models.dart';
import '../auth/auth_providers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.claimId});

  final String claimId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send({Uint8List? image}) {
    final text = _controller.text;
    if (text.trim().isEmpty && image == null) return;
    final uid = ref.read(currentUserIdProvider);
    final notifier = ref.read(dataStoreProvider.notifier);
    try {
      notifier.sendMessage(
        claimId: widget.claimId,
        senderId: uid,
        senderName: ref.read(currentUserNameProvider),
        text: text,
        image: image,
      );
      _controller.clear();
      if (AppConfig.demoMode) notifier.demoCounterpartReply(widget.claimId, uid);
    } on StoreException catch (e) {
      showToast(context, e.message);
    }
  }

  Future<void> _attach() async {
    final bytes = await pickImageBytes(context);
    if (bytes != null) _send(image: bytes);
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(dataStoreProvider);
    final uid = ref.watch(currentUserIdProvider);
    final claim = store.claimById(widget.claimId);

    if (claim == null || (claim.claimantId != uid && claim.reportOwnerId != uid)) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: EmptyState(
            icon: Icons.lock_outline_rounded,
            title: 'Chat tidak tersedia',
            message: 'Kamu bukan peserta percakapan ini.',
          ),
        ),
      );
    }

    final otherName = claim.claimantId == uid ? claim.reportOwnerName : claim.claimantName;
    final messages = store.messagesFor(claim.id).reversed.toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(otherName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text(
              claim.reportTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          const HomeAction(),
          IconButton(
            tooltip: 'Detail klaim',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => context.push('/claims/${claim.id}'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!claim.chatActive)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.outline,
              child: Text(
                'Chat diarsipkan (${claim.status.label.toLowerCase()}). Kamu masih bisa membaca riwayatnya.',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: EmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Belum ada pesan',
                      message: 'Sapa dulu untuk mengatur serah terima.',
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: messages.length,
                    itemBuilder: (context, i) => _Bubble(
                      key: ValueKey(messages[i].id),
                      message: messages[i],
                      mine: messages[i].senderId == uid,
                    ),
                  ),
          ),
          if (claim.chatActive)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.outline)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Kirim foto',
                      icon: const Icon(Icons.image_rounded, color: AppColors.amalfiTile),
                      onPressed: _attach,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Tulis pesan...',
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      tooltip: 'Kirim',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.citrusZest,
                        foregroundColor: AppColors.ink,
                      ),
                      icon: const Icon(Icons.send_rounded),
                      onPressed: _send,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({super.key, required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) {
      return FadeSlideIn(
        offset: 10,
        duration: const Duration(milliseconds: 300),
        child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.creamGelato,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              message.text ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        ),
      );
    }

    final bg = mine ? AppColors.amalfiTile : Colors.white;
    final fg = mine ? Colors.white : AppColors.ink;

    return FadeSlideIn(
      offset: 10,
      duration: const Duration(milliseconds: 300),
      child: Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
          border: mine ? null : Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.image != null)
              Padding(
                padding: EdgeInsets.only(bottom: message.text != null ? 8 : 4),
                child: GestureDetector(
                  onTap: () => showImagePreview(context, message.image!),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(message.image!, width: 220, fit: BoxFit.cover),
                  ),
                ),
              ),
            if (message.text != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(message.text!, style: TextStyle(color: fg, height: 1.4)),
              ),
            const SizedBox(height: 2),
            Text(
              formatTime(message.createdAt),
              style: TextStyle(fontSize: 11, color: mine ? Colors.white70 : AppColors.inkSoft),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
