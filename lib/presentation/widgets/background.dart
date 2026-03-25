import 'package:flutter/material.dart';

class HomeBackground extends StatelessWidget {
  final bool showSubtractImage;
  const HomeBackground({super.key, required this.showSubtractImage});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E2D67), Color(0xFF101944)],
            ),
          ),
        ),
        Positioned(
          top: 90,
          left: 80,
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x558B6BFF), Color(0x008B6BFF)],
                stops: [0.15, 1.0],
              ),
            ),
          ),
        ),if(showSubtractImage)
          Positioned(
            left: 0,
            right: 0,
            bottom: -125,
            child: Image.asset(
            'assets/images/Subtract.png',
            width: MediaQuery.sizeOf(context).width,
            fit: BoxFit.fitWidth,
            alignment: Alignment.bottomCenter,
          ),
        ),
        Positioned(
          top: 400,
          left: 80,
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x338B6BFF), Color(0x008B6BFF)],
                stops: [0.25, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}