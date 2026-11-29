import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Shown on read-heavy screens when connectivity is lost. Ordering actions
/// remain disabled because the backend must authorise every order.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.isOffline});

  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    if (!isOffline) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: AppColors.warning,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: const Row(
          children: <Widget>[
            Icon(Icons.wifi_off, size: 16, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'No internet connection. Some information may be unavailable.',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
