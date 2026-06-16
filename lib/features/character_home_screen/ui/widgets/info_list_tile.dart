import 'package:flutter/material.dart';

class InfoListTile extends StatelessWidget {
  const InfoListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: Theme
              .of(context)
              .primaryColor
              .withOpacity(0.2),
          radius: 20,
          child: Icon(icon, color: Theme
              .of(context)
              .primaryColor, size: 20),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme
                .of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontSize: 12)),
            const SizedBox(height: 2),
            Text(subtitle, style: Theme
                .of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontSize: 15),),
          ],
        ),
      ],
    );
  }
}
