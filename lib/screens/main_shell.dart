import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'route_screen.dart';
import 'documents_screen.dart';
import 'vehicle_screen.dart';
import 'driver_screen.dart';
import 'messages_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<_TabItem> _tabs = const [
    _TabItem(
      label: 'Sefer',
      icon: Icons.map_outlined,
      activeIcon: Icons.map,
    ),
    _TabItem(
      label: 'Evraklar',
      icon: Icons.description_outlined,
      activeIcon: Icons.description,
    ),
    _TabItem(
      label: 'Araç',
      icon: Icons.build_outlined,
      activeIcon: Icons.build,
    ),
    _TabItem(
      label: 'Sürücü',
      icon: Icons.timer_outlined,
      activeIcon: Icons.timer,
    ),
    _TabItem(
      label: 'Mesajlar',
      icon: Icons.chat_outlined,
      activeIcon: Icons.chat,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isDark = appState.isDarkMode;
    final unreadMessages = appState.unreadMessages;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          DashboardScreen(), // Tab 0: Sefer (shows dashboard + route overview)
          DocumentsScreen(),
          VehicleScreen(),
          DriverScreen(),
          MessagesScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == 4) {
              // Mark messages read when opening
              appState.markMessagesRead();
            }
            setState(() => _currentIndex = index);
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.map_outlined),
              activeIcon: const Icon(Icons.map),
              label: _tabs[0].label,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.description_outlined),
              activeIcon: const Icon(Icons.description),
              label: _tabs[1].label,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.build_outlined),
              activeIcon: const Icon(Icons.build),
              label: _tabs[2].label,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.timer_outlined),
              activeIcon: const Icon(Icons.timer),
              label: _tabs[3].label,
            ),
            BottomNavigationBarItem(
              icon: unreadMessages > 0
                  ? Badge(
                      label: Text('$unreadMessages'),
                      child: const Icon(Icons.chat_outlined),
                    )
                  : const Icon(Icons.chat_outlined),
              activeIcon: const Icon(Icons.chat),
              label: _tabs[4].label,
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _TabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

// ─── Alert Banner widget used across screens ──────────────────────────────────

class AlertBanner extends StatelessWidget {
  final String message;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final VoidCallback? onClose;

  const AlertBanner({
    super.key,
    required this.message,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: backgroundColor,
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onClose != null)
            GestureDetector(
              onTap: onClose,
              child: Icon(Icons.close, color: textColor, size: 18),
            ),
        ],
      ),
    );
  }
}
