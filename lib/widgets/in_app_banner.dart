import 'package:flutter/material.dart';

import '../providers/notifications_provider.dart';

/// Всплывающий баннер о новом сообщении в другом чате.
///
/// Показывается только внутри чата (см. `NotificationNotifier`).
/// Тап по баннеру открывает чат, из которого пришло сообщение.
class InAppBanner extends StatelessWidget {
  const InAppBanner({
    super.key,
    required this.data,
    required this.onTap,
  });

  final BannerData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF3A4149) : Colors.white;
    final fg = isDark ? const Color(0xFFF5F5F5) : const Color(0xFF1F2328);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Material(
          color: bg,
          elevation: 6,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.chat_bubble_outline, size: 22, color: fg),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          // Для группы — «название: имя», для личного — имя.
                          // Имя — display_name отправителя (фоллбек client_id).
                          data.groupName != null
                              ? '${data.groupName}: ${data.fromName ?? data.from}'
                              : (data.fromName ?? data.from),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: fg,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: fg.withValues(alpha: 0.75),
                            fontSize: 14,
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
      ),
    );
  }
}
