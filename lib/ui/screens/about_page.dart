import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              TitleBar(),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  vertical: 16.0,
                  horizontal: 128.0,
                ),
                child: Column(
                  spacing: 144.0,
                  children: [
                    Text("About Us", style: theme.textTheme.displayLarge),
                    Text(
                      "Through the Noise Film Festival was created in response to a world overwhelmed by information. In an age of constant headlines, viral content, and algorithm-driven media, truth is often difficult to define. This festival brings together films that challenge perception, question narratives, and explore the blurred line between fact and fiction in modern media.",
                      style: theme.textTheme.bodyLarge,
                      textAlign: .start,
                    ),
                    Text(
                      "We support filmmakers and storytellers who are unafraid to confront misinformation, media manipulation, and the growing influence of artificial intelligence. The festival highlights work that challenges systems, amplifies overlooked voices, and encourages critical thinking.",
                      style: theme.textTheme.bodyLarge,
                      textAlign: .end,
                    ),
                    Text(
                      "Through curated screenings, panel discussions, and filmmaker Q&As, Through the Noise creates an environment where audiences can engage beyond the screen. The festival is not only a place to watch films, but a space to question, discuss, and better understand how media shapes the world around us.",
                      style: theme.textTheme.bodyLarge,
                      textAlign: .start,
                    ),
                    Text(
                      "Our mission is to promote media literacy and inspire audiences to think critically about the information they consume. By bringing film, conversation, and education, Through the Noise empowers individuals to navigate complexity, challenge misinformation, and seek clarity.",
                      style: theme.textTheme.bodyLarge,
                      textAlign: .end,
                    ),
                  ],
                ),
              ),
              BottomBar(),
            ],
          ),
        ),
      ),
    );
  }
}
