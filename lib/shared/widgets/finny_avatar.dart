import 'package:flutter/material.dart';

/// Shared Finny avatar widget with the profile image.
class FinnyAvatar extends StatelessWidget {
  final double radius;

  const FinnyAvatar({super.key, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: const AssetImage('assets/images/finny_avatar.png'),
    );
  }
}
