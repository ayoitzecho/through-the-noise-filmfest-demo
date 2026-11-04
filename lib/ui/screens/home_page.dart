import 'package:flutter/material.dart';
import 'package:through_the_noise_demo/ui/components/bottom_bar.dart';

import '../components/title_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Column(
              children: [TitleBar(), Image.asset("assets/hero_image.png")],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 32.0,
                horizontal: 72.0,
              ),
              child: Column(
                children: [
                  // TODO combine each header into one widget
                  // Header 1
                  Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      Text(
                        "Who we are",
                        style: theme.textTheme.displayLarge,
                        textAlign: .end,
                      ),
                      Text(
                        "Through the Noise Film Festival is a collective of filmmakers, designers, and storytellers dedicated to exploring the intersection of media, technology, and truth. We are driven by a shared mission to challenge misinformation and create space for critical conversations through film. By blending investigative storytelling with visual expression, we aim to engage audiences in a deeper understanding of how media shapes perception in today’s digital world.",
                        style: theme.textTheme.bodyLarge,
                        textAlign: .end,
                      ),
                      // TODO underline this
                      Text("learn more", textAlign: .end),
                    ],
                  ),
                  Image.asset("assets/home_image_1.png"),
                  // Header 2
                  Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      Text(
                        "Who we support",
                        style: theme.textTheme.displayLarge,
                        textAlign: .start,
                      ),
                      Text(
                        "Through the Noise proudly supports the News Literacy Project, an organization dedicated to helping individuals identify misinformation and navigate today’s complex media landscape. A portion of all festival proceeds contributes to advancing media literacy education, empowering people to think critically, verify sources, and engage responsibly with the information they consume.",
                        style: theme.textTheme.bodyLarge,
                        textAlign: .start,
                      ),
                      // TODO underline this
                      Text("learn more", textAlign: .start),
                    ],
                  ),
                  Image.asset("assets/home_image_2.png", height: 540.0),
                ],
              ),
            ),
            BottomBar(),
          ],
        ),
      ),
    );
  }
}
