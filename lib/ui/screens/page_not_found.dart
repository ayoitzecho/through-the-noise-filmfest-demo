import 'package:flutter/material.dart';

import '../components/bottom_bar.dart';
import '../components/title_bar.dart';
import 'home_page.dart';

class PageNotFound extends StatelessWidget {
  const PageNotFound({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [TitleBar(), _content(context), BottomBar()]),
    );
  }

  Widget _content(BuildContext context) {
    return Column(
      children: [
        Text("404"),
        Text("Page not found"),
        ElevatedButton(
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (context) => HomePage()));
          },
          child: Text("Go back home"),
        ),
      ],
    );
  }
}
