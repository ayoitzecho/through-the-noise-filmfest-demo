import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:url_launcher/url_launcher.dart';

import '../screens/about_page.dart';

class BottomBar extends StatelessWidget {
  @Preview(name: "Bottom Bar")
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainer),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48.0, vertical: 16.0),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            // Column 1
            Column(
              crossAxisAlignment: .start,
              spacing: 24.0,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => AboutPage(),
                      ),
                    );
                  },
                  child: Text("About"),
                ),
                InkWell(onTap: () {}, child: Text("Join Our Team")),
              ],
            ),
            // Column 2
            Column(children: [Image.asset("logo_image.png", height: 120)]),
            // Column 3
            Column(
              crossAxisAlignment: .start,
              spacing: 16.0,
              children: [
                Text("125 Signal Street, Suite 204\nNew York, NY 10012"),
                InkWell(
                  child: Text("info@throughthenoise.fest"),
                  onTap: () =>
                      _redirect(Uri.parse("mailto:info@throughthenoise.fest")),
                ),
                InkWell(
                  child: Text("(555) 901- 1011"),
                  onTap: () => _redirect(Uri.parse("tel:+15559011011")),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _redirect(Uri resource) async {
    if (!await launchUrl(resource)) {
      debugPrint("Could not launch $resource");
    }
  }
}
