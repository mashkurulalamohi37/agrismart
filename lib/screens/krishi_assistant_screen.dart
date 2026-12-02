import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../models/app_models.dart';
import '../providers/app_state.dart';

class KrishiAssistantScreen extends StatefulWidget {
  final AppStateProvider state;

  const KrishiAssistantScreen({
    super.key,
    required this.state,
  });

  @override
  State<KrishiAssistantScreen> createState() => _KrishiAssistantScreenState();
}

class _KrishiAssistantScreenState extends State<KrishiAssistantScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _send() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      widget.state.sendChatMessage(text);
      _textController.clear();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isBn = state.currentLanguage == 'bn';
    final messages = state.chatMessages;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.tr('assistant_title'),
              style: AppTypography.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            Text(
              isBn ? 'বাংলা ও ইংরেজিতে সার্বক্ষণিক কৃষি সহায়তা' : '24/7 AI Agricultural Advice',
              style: AppTypography.labelSmall.copyWith(color: AppColors.primaryEmerald),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: state.tr('voice_reading'),
            icon: Icon(
              state.isVoiceSpeaking ? Icons.volume_up_rounded : Icons.volume_mute_rounded,
              color: state.isVoiceSpeaking ? AppColors.primaryEmerald : AppColors.textMuted,
            ),
            onPressed: state.toggleVoiceReading,
          ),
          IconButton(
            tooltip: 'Language Toggle',
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryWash,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryMint.withOpacity(0.4)),
              ),
              child: Text(
                isBn ? 'EN' : 'বাং',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primaryForest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            onPressed: state.toggleLanguage,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Voice read-aloud active notice
          if (state.isVoiceSpeaking)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: AppColors.primaryWash,
              child: Row(
                children: [
                  const Icon(Icons.record_voice_over_rounded, size: 16, color: AppColors.primaryEmerald),
                  const SizedBox(width: 8),
                  Text(
                    isBn ? 'ভয়েস রিডিং সক্রিয় রয়েছে' : 'Voice synthesis active (Bangla / English)',
                    style: AppTypography.labelSmall.copyWith(color: AppColors.primaryForest),
                  ),
                ],
              ),
            ),

          // Messages View
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                return _buildMessageBubble(msg, isBn);
              },
            ),
          ),

          // Typing indicator
          if (state.isAiTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppColors.primaryEmerald)),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isBn ? 'কৃষি এআই উত্তর প্রস্তুত করছে...' : 'Krishi AI is drafting response...',
                    style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),

          // Quick Inquiry Prompt Chips
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildPromptChip(isBn ? 'ধানের পাতা হলুদ হওয়ার সমাধান' : 'Rice leaf yellowing remedies'),
                _buildPromptChip(isBn ? 'আলুর নাবি ধসা রোগ প্রতিরোধ' : 'Potato late blight prevention'),
                _buildPromptChip(isBn ? 'আমন ধানের সুষম সার ডোজ' : 'Fertilizer doses for Aman'),
              ],
            ),
          ),

          // Chat Input Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: InputDecoration(
                        hintText: state.tr('chat_hint'),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 48,
                    height: 48, // 48dp touch target
                    decoration: BoxDecoration(
                      color: AppColors.primaryForest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptChip(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(text),
        labelStyle: AppTypography.labelSmall.copyWith(color: AppColors.primaryForest, fontSize: 11),
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.borderStrong),
        onPressed: () {
          _textController.text = text;
          _send();
        },
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isBn) {
    final isUser = msg.isUser;
    final text = isBn ? msg.textBn : msg.textEn;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primaryWash,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primaryMint.withOpacity(0.4)),
              ),
              child: const Icon(Icons.eco_rounded, size: 18, color: AppColors.primaryEmerald),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser ? AppColors.primaryForest : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isUser ? AppColors.primaryForest : AppColors.borderDefault,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: AppTypography.bodyMedium.copyWith(
                      color: isUser ? Colors.white : AppColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                  if (msg.quickChipsBn != null && !isUser) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: (isBn ? msg.quickChipsBn! : (msg.quickChipsEn ?? msg.quickChipsBn!)).map((chip) {
                        return InkWell(
                          onTap: () {
                            _textController.text = chip;
                            _send();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryWash,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              chip,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.primaryForest,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}
