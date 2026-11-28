import 'package:flutter/material.dart';

import '../../khan_colors.dart';
import 'yakout_webview.dart';

class YakoutChatPage extends StatelessWidget {
  const YakoutChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: khanBackground,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: khanSecondaryDark,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: khanGold,
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Yakout'),
                Text(
                  'KHAN AI assistant',
                  style: TextStyle(
                    color: khanLightGold,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: const YakoutWebView(),
    );
  }
}
