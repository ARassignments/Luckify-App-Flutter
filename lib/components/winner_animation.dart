import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class WinnerAnimation extends StatefulWidget {
  final List<String> candidates;
  WinnerAnimation({required this.candidates});

  @override
  _WinnerAnimationState createState() => _WinnerAnimationState();
}

class _WinnerAnimationState extends State<WinnerAnimation> {
  late ConfettiController _confettiController;
  late String _current;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: Duration(seconds: 2));
    _current = widget.candidates.isNotEmpty
        ? widget.candidates[_rng.nextInt(widget.candidates.length)]
        : '';
    _start();
  }

  void _start() async {
    // quick text shuffle for 2 seconds
    final end = DateTime.now().add(Duration(milliseconds: 1800));
    while (DateTime.now().isBefore(end)) {
      await Future.delayed(Duration(milliseconds: 80));
      setState(() {
        _current = widget.candidates[_rng.nextInt(widget.candidates.length)];
      });
    }
    _confettiController.play();
    await Future.delayed(Duration(milliseconds: 1000));
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      child: Container(
        padding: EdgeInsets.all(20),
        width: 300,
        height: 220,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Text(
                'Winner',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Center(
              child: Text(
                _current,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.6,
                numberOfParticles: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
