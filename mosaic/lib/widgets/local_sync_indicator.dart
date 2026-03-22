import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/sync_service.dart';

/// Animated pulse indicator that shows local-first sync status.
/// Cyan = online/synced, Grey = offline
class LocalSyncIndicator extends StatefulWidget {
  const LocalSyncIndicator({super.key});

  @override
  State<LocalSyncIndicator> createState() => _LocalSyncIndicatorState();
}

class _LocalSyncIndicatorState extends State<LocalSyncIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SyncStatus>(
      stream: SyncService.instance.statusStream,
      initialData: SyncService.instance.currentStatus,
      builder: (context, snapshot) {
        final status = snapshot.data ?? SyncStatus.offline;
        final isOnline = status == SyncStatus.synced;
        final dotColor = isOnline ? AppColors.neonCyan : AppColors.offline;
        final label = switch (status) {
          SyncStatus.synced => 'Local-Sync Active',
          SyncStatus.syncing => 'Syncing...',
          SyncStatus.offline => 'Offline Mode',
        };

        return GestureDetector(
          onTap: () {
            // Toggle for demo/debug
            if (status == SyncStatus.offline) {
              SyncService.instance.simulateOnline();
            } else {
              SyncService.instance.simulateOffline();
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: dotColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, _) {
                    return Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor.withOpacity(
                          isOnline ? _pulseAnimation.value : 1.0,
                        ),
                        boxShadow: isOnline
                            ? [
                                BoxShadow(
                                  color: dotColor.withOpacity(0.6),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                )
                              ]
                            : [],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: dotColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
