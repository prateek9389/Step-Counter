import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors_extension.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/common/floating_page_header.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final isToday =
        now.year == time.year && now.month == time.month && now.day == time.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = yesterday.day == time.day &&
        yesterday.month == time.month &&
        yesterday.year == time.year;

    final hour =
        time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final ampm = time.hour >= 12 ? 'PM' : 'AM';
    final minute = time.minute.toString().padLeft(2, '0');
    final timeString = '$hour:$minute $ampm';

    if (isToday) return 'Today, $timeString';
    if (isYesterday) return 'Yesterday, $timeString';
    return '${time.day}/${time.month}/${time.year}, $timeString';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationState = ref.watch(notificationProvider);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    return Scaffold(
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
          child: FloatingScrollHeaderLayout(
            headerHeight: 68,
            header: const SubPageHeader(
              title: 'Notifications',
              subtitle: 'Activity milestones & goal alerts',
            ),
            bodyBuilder: (context, topInset) => CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: topInset)),
                if (notificationState.notifications.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: colors.softGreenFill,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications_none_rounded,
                            size: 32,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No new notifications',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 15,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList.builder(
                    itemCount: notificationState.notifications.length,
                    itemBuilder: (context, index) {
                      final notif = notificationState.notifications[index];
                      final isSuccess = notif.type == 'success';
                      final iconColor =
                          isSuccess ? colors.homeStatActiveTimeIcon : accent;
                      final iconData = isSuccess
                          ? Icons.check_circle_outline_rounded
                          : Icons.notifications_active_rounded;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14.0),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: colors.cardBorder,
                            width: colors.cardBorderWidth,
                          ),
                          boxShadow: isDark ? null : colors.cardShadow,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: iconColor.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(iconData, color: iconColor, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notif.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            fontFamily: 'Outfit',
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _formatTime(notif.createdAt),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontFamily: 'Inter',
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    notif.body,
                                    style: TextStyle(
                                      color: colors.textSecondary,
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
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
      ),
    );
  }
}
