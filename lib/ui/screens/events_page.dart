import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/film_marquee.dart';
import '../components/title_bar.dart';

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [TitleBar(), _content(context), BottomBar()]),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SizedBox(height: 32.0),
        Text("Featured Films", style: theme.textTheme.displayLarge),
        Text("Now streaming, 03/27 - 03/29"),
        // Every film, scrolling like the title bar's ticker. Same 640 px
        // the placeholder here took up.
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 40.0),
          child: FilmMarquee(height: 560.0),
        ),
        Image.asset("events_image_1.png"),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 120.0,
            vertical: 60.0,
          ),
          child: Text(
            "From investigative documentaries to narrative films and experimental media, Through the Noise highlights stories that challenge perception and expose the systems behind modern information. Each selection is chosen for its ability to spark conversation, question authority, and reveal the complexities of truth in a rapidly evolving media landscape.",
            style: theme.textTheme.bodyLarge,
          ),
        ),
        Stack(
          alignment: .center,
          clipBehavior: .none,
          children: [
            Positioned(
              bottom: -32.0,
              child: Image.asset("featured_director_frame.png"),
            ),
            Image.asset("featured_director.png"),
          ],
        ),
        Text("Featured Director", style: theme.textTheme.displayLarge),
        Text("Jeff Orlowski- Yang", style: theme.textTheme.headlineLarge),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 120.0,
            vertical: 60.0,
          ),
          child: Text(
            "Jeff Orlowski-Yang is a documentary filmmaker known for exploring the impact of technology on society. In The Social Dilemma, he highlights how social media platforms influence behavior and shape public perception. His work encourages audiences to think critically about the systems they engage with every day.",
            style: theme.textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}
