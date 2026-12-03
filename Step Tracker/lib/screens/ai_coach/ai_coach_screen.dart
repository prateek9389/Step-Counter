import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../core/theme/app_colors_extension.dart';
import '../../providers/ai_coach_provider.dart';
import '../../widgets/common/floating_page_header.dart';
import '../../widgets/shimmer_loader.dart';

class AiCoachScreen extends ConsumerStatefulWidget {
  const AiCoachScreen({super.key});

  @override
  ConsumerState<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends ConsumerState<AiCoachScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage([String? text]) {
    final msg = text ?? _msgController.text;
    if (msg.trim().isEmpty) return;

    ref.read(aiCoachProvider.notifier).sendMessage(msg);
    _msgController.clear();
  }

  Future<void> _toggleListening() async {
    const dangerColor = Color(0xFFEF4444);
    const warningColor = Color(0xFFF59E0B);

    if (!_isListening) {
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Microphone permission is required to use voice input.',
              ),
              backgroundColor: dangerColor,
            ),
          );
        }
        return;
      }

      bool available = false;
      try {
        available = await _speech.initialize(
          onStatus: (val) {
            if (val == 'done' || val == 'notListening') {
              if (mounted) setState(() => _isListening = false);
            }
          },
          onError: (val) {
            if (mounted) {
              setState(() => _isListening = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Speech error: ${val.errorMsg}'),
                  backgroundColor: dangerColor,
                ),
              );
            }
          },
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not initialize speech recognition. Please restart the app.',
              ),
              backgroundColor: dangerColor,
            ),
          );
        }
        return;
      }

      if (available) {
        if (mounted) setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            if (mounted) {
              setState(() {
                _msgController.text = val.recognizedWords;
              });
            }
          },
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Speech recognition is not available on this device.',
              ),
              backgroundColor: warningColor,
            ),
          );
        }
      }
    } else {
      if (mounted) setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(aiCoachProvider, (previous, next) {
      if (previous == null ||
          next.messages.length != previous.messages.length ||
          next.isTyping != previous.isTyping) {
        _scrollToBottom();
      }
    });

    final coachState = ref.watch(aiCoachProvider);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.light,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
      child: Scaffold(
        backgroundColor: colors.background,
        body: Container(
          decoration: BoxDecoration(
            color: colors.hasGradientBackground ? null : colors.background,
            gradient: colors.hasGradientBackground
                ? LinearGradient(
                    colors: [colors.background, colors.backgroundGradientEnd],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Scrollable chat with floating/immediately-reappearing header
                Expanded(
                  child: FloatingScrollHeaderLayout(
                    headerHeight: 70,
                    alwaysShowDivider: true,
                    header: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          HeaderCircleButton(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).maybePop(),
                            tooltip: 'Back',
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 40,
                            height: 40,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: colors.softGreenFill,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.cardBorder,
                                width: 1,
                              ),
                            ),
                            child: Image.asset(
                              'assets/images/robot_coach.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.smart_toy_rounded,
                                color: accent,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Step Tracker Coach',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    fontFamily: 'Outfit',
                                    color: colors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: colors.limeAccent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Online',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontFamily: 'Inter',
                                        color: colors.textSecondary,
                                        fontWeight: FontWeight.w600,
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
                    bodyBuilder: (context, topInset) => CustomScrollView(
                      controller: _scrollController,
                      physics: const ClampingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: SizedBox(height: topInset)),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                          sliver: SliverList.builder(
                            itemCount: coachState.messages.length,
                            itemBuilder: (context, idx) {
                              final msg = coachState.messages[idx];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: Row(
                                  mainAxisAlignment: msg.isUser
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (!msg.isUser) ...[
                                      Container(
                                        width: 30,
                                        height: 30,
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: colors.softGreenFill,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: colors.cardBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Image.asset(
                                          'assets/images/robot_coach.png',
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, _, _) => Icon(
                                            Icons.smart_toy_rounded,
                                            color: accent,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: msg.isUser
                                              ? colors.periodSelectedBg
                                              : colors.cardBackground,
                                          border: msg.isUser
                                              ? null
                                              : Border.all(
                                                  color: colors.cardBorder,
                                                  width: colors.cardBorderWidth,
                                                ),
                                          boxShadow:
                                              isDark ? null : colors.cardShadow,
                                          borderRadius: BorderRadius.only(
                                            topLeft: const Radius.circular(20),
                                            topRight: const Radius.circular(20),
                                            bottomLeft: msg.isUser
                                                ? const Radius.circular(20)
                                                : const Radius.circular(4),
                                            bottomRight: msg.isUser
                                                ? const Radius.circular(4)
                                                : const Radius.circular(20),
                                          ),
                                        ),
                                        child: Text(
                                          msg.text,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontFamily: 'Inter',
                                            height: 1.45,
                                            color: msg.isUser
                                                ? colors.periodSelectedText
                                                : colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Typing Loader Indicator
                if (coachState.isTyping)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const ShimmerLoader(
                          width: 60,
                          height: 28,
                          borderRadius: 14,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Typing...',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'Inter',
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Suggested Chips
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: coachState.suggestions.length,
                    itemBuilder: (context, idx) {
                      final suggestion = coachState.suggestions[idx];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ActionChip(
                          label: Text(
                            suggestion,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          backgroundColor: colors.cardBackground,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: colors.cardBorder,
                              width: colors.cardBorderWidth,
                            ),
                          ),
                          onPressed: () => _sendMessage(suggestion),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Message Input Field
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Ask your AI coach...',
                            hintStyle: TextStyle(
                              color: colors.textMuted,
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                            ),
                            filled: true,
                            fillColor: colors.cardBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: colors.cardBorder,
                                width: colors.cardBorderWidth,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: colors.cardBorder,
                                width: colors.cardBorderWidth,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: accent,
                                width: 1.5,
                              ),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isListening
                                    ? Icons.mic_off_rounded
                                    : Icons.mic_rounded,
                                color: _isListening
                                    ? const Color(0xFFEF4444)
                                    : accent,
                              ),
                              onPressed: _toggleListening,
                            ),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: colors.periodSelectedBg,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _sendMessage(),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(
                              Icons.send_rounded,
                              color: colors.periodSelectedText,
                              size: 20,
                            ),
                          ),
                        ),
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
}
