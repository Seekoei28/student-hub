
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

// STUDENTHUB SIDEBAR NAVIGATION OPTIONS.
const List<Map<String, dynamic>> navigationItems = [
  {'title': 'Dashboard', 'icon': Icons.dashboard},
  {'title': 'Study Rooms', 'icon': Icons.groups},
  {'title': 'My Notes', 'icon': Icons.description},
  {'title': 'Progress', 'icon': Icons.trending_up},
  {'title': 'Module Registration', 'icon': Icons.menu_book},
  {'title': 'Assignments', 'icon': Icons.assignment_turned_in},
  {'title': 'Goals', 'icon': Icons.flag},
  {'title': 'Events', 'icon': Icons.event},
  {'title': 'Applications', 'icon': Icons.assignment},
  {'title': 'Noticeboard', 'icon': Icons.campaign},
  {'title': 'Notifications', 'icon': Icons.notifications},
  {'title': 'Settings', 'icon': Icons.settings},
];

// INDIVIDUAL SIDEBAR NAVIGATION ITEM.
class SidebarItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.title,
    this.selected = false,
    required this.onTap,
  });

  @override
  State<SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<SidebarItem> {
  // Tracks whether the mouse is currently over this button.
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    // Determine the button background based on its state.
    final Color backgroundColor = widget.selected
        ? AppColors.primary.withValues(alpha: 0.30)
        : isHovered
            ? AppColors.primary.withValues(alpha: 0.35)
            : Colors.transparent;

    // Determine the border colour based on its state.
    final Color borderColor = isHovered
        ? AppColors.lightPurple
        : widget.selected
            ? AppColors.lightPurple.withValues(alpha: 0.75)
            : AppColors.primary.withValues(alpha: 0.45);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: MouseRegion(
        // Activate the hover effect when the mouse enters.
        onEnter: (_) {
          setState(() {
            isHovered = true;
          });
        },

        // Remove the hover effect when the mouse leaves.
        onExit: (_) {
          setState(() {
            isHovered = false;
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: isHovered ? 1.5 : 1,
            ),
          ),

          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: widget.onTap,

              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),

                // Navigation icon.
                leading: Icon(
                  widget.icon,
                  size: 21,
                  color: widget.selected || isHovered
                      ? AppColors.lightPurple
                      : Colors.white70,
                ),

                // Navigation title.
                title: Text(
                  widget.title,
                  style: TextStyle(
                    color: widget.selected || isHovered
                        ? Colors.white
                        : Colors.white70,
                    fontSize: 14,
                    fontWeight: widget.selected
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
