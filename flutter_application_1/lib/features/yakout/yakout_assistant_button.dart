import 'package:flutter/material.dart';

import '../../khan_colors.dart';
import 'yakout_chat_page.dart';

class YakoutAssistantButton extends StatelessWidget {
  const YakoutAssistantButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      tooltip: 'Chat with Yakout',
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const YakoutChatPage())),
      backgroundColor: khanDark,
      foregroundColor: khanGold,
      icon: const Icon(Icons.auto_awesome_rounded),
      label: const Text('Yakout'),
    );
  }
}
