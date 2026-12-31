import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

/// Placeholder until the sign-in approach is decided.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: MessageView(
        icon: 'profile',
        title: "You're browsing as a guest",
        message:
            'Searching and saving work without an account. '
            'Sharing your own finds is coming next.',
        actionLabel: 'Explore',
        onAction: () => context.go('/'),
      ),
    ),
  );
}
