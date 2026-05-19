import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [
    _ChatMessage(
      text: 'Merhaba Mehmet bey, iyi yolculuklar. Edirne kapısından geçerken '
          'lütfen kırmızı şeride gidin, ekspres geçiş aktif.',
      isFromDispatch: true,
      time: '06:15',
      senderName: 'Dispatch - Ali K.',
    ),
    _ChatMessage(
      text: 'Anlaşıldı, teşekkürler. Şu an E80 üzerindeyim, yollar temiz.',
      isFromDispatch: false,
      time: '06:22',
      senderName: 'Mehmet Y.',
    ),
    _ChatMessage(
      text: 'Bolu geçişinde sis uyarısı var, hız sınırına dikkat edin. '
          'Tahmini sis: 07:30\'a kadar.',
      isFromDispatch: true,
      time: '07:05',
      senderName: 'Dispatch - Ali K.',
    ),
    _ChatMessage(
      text: 'Tamam, hızı düşürdüm. Bolu girişindeyim.',
      isFromDispatch: false,
      time: '07:18',
      senderName: 'Mehmet Y.',
    ),
    _ChatMessage(
      text: 'Müşteri Hamburg Limanı\'nda sizin için bekliyor. '
          'Varışta +49 40 1234567 numaralı kişiyi arayın.',
      isFromDispatch: true,
      time: '09:30',
      senderName: 'Dispatch - Ali K.',
    ),
    _ChatMessage(
      text: 'Numara kaydedildi. Araçta yakıt 65% seviyesinde, Gerede\'de dolduracağım.',
      isFromDispatch: false,
      time: '09:45',
      senderName: 'Mehmet Y.',
    ),
    _ChatMessage(
      text: '⚠️ ACİL: Sofia\'da gümrük kapısı 14:00-16:00 arası kapalı. '
          'Rotanızı güncelledik, alternatif güzergah eklendi.',
      isFromDispatch: true,
      time: '11:20',
      senderName: 'Dispatch - Ali K.',
      isUrgent: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    setState(() {
      _messages.add(_ChatMessage(
        text: text,
        isFromDispatch: false,
        time:
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        senderName: 'Mehmet Y.',
      ));
    });
    _controller.clear();
    context.read<AppState>().sendMessage(text);

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mesajlar'),
            Text(
              'Dispatch Merkezi',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.primaryGreenLight,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            tooltip: 'Dispatch\'i Ara',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('📞 Dispatch merkezi aranıyor...'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // ─── Status Bar ────────────────────────────────────────────────────
          _DispatchStatusBar(),

          // ─── Messages List ─────────────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.standardPadding, vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final prevMsg = index > 0 ? _messages[index - 1] : null;
                final showDateDivider = prevMsg == null ||
                    prevMsg.isFromDispatch != msg.isFromDispatch;

                return Column(
                  children: [
                    if (index == 0) _DateDivider(label: 'Bugün'),
                    _MessageBubble(message: msg),
                    const SizedBox(height: 4),
                  ],
                );
              },
            ),
          ),

          // ─── Input Box ─────────────────────────────────────────────────────
          _MessageInput(
            controller: _controller,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class _DispatchStatusBar extends StatelessWidget {
  const _DispatchStatusBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.primaryGreen.withAlpha(15),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.primaryGreenLight,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Dispatch çevrimiçi  •  Sefer: SEFER-2024-001',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.primaryGreenLight,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateDivider extends StatelessWidget {
  final String label;

  const _DateDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                label,
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isFromDispatch;
  final String time;
  final String senderName;
  final bool isUrgent;

  const _ChatMessage({
    required this.text,
    required this.isFromDispatch,
    required this.time,
    required this.senderName,
    this.isUrgent = false,
  });
}

class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDispatch = message.isFromDispatch;

    final bubbleColor = message.isUrgent
        ? AppColors.critical.withAlpha(40)
        : isDispatch
            ? (isDark ? AppColors.darkCardElevated : const Color(0xFFE8F5E9))
            : (isDark
                ? AppColors.primaryGreen.withAlpha(80)
                : AppColors.primaryGreen);

    final textColor = message.isUrgent
        ? AppColors.errorRedLight
        : isDispatch
            ? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
            : (isDark ? AppColors.darkTextPrimary : Colors.white);

    return Align(
      alignment:
          isDispatch ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isDispatch ? 4 : 16),
              bottomRight: Radius.circular(isDispatch ? 16 : 4),
            ),
            border: message.isUrgent
                ? Border.all(color: AppColors.critical, width: 1.5)
                : null,
          ),
          child: Column(
            crossAxisAlignment: isDispatch
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: [
              if (isDispatch) ...[
                Text(
                  message.senderName,
                  style: TextStyle(
                    color: message.isUrgent
                        ? AppColors.errorRedLight
                        : AppColors.accentAmber,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                message.text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.time,
                    style: TextStyle(
                      color: textColor.withAlpha(150),
                      fontSize: 11,
                    ),
                  ),
                  if (!isDispatch) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.done_all,
                      size: 14,
                      color: textColor.withAlpha(150),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _MessageInput({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: theme.dividerTheme.color ?? AppColors.darkDivider,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.attach_file),
              color: theme.colorScheme.onSurface.withAlpha(120),
              onPressed: () {},
            ),
            Expanded(
              child: TextField(
                controller: controller,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'Mesaj yazın...',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkCardElevated
                      : const Color(0xFFF5F5F5),
                ),
                onSubmitted: (_) => onSend(),
                textInputAction: TextInputAction.send,
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: AppColors.primaryGreen,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onSend,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(
                    Icons.send,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
