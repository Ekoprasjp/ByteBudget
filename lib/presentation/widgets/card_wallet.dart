import 'package:bytebudget/core/constants/wallet_type.dart';
import 'package:flutter/material.dart';

class CardWallet extends StatelessWidget {
  static const int styleCount = 5;

  final String name;
  final WalletType type;
  final Icon logo;
  final String cardNumberMasked;
  final String holderName;
  final String expiry;
  final int? styleIndex;
  final String? styleSeed;

  const CardWallet({
    super.key,
    required this.name,
    required this.type,
    required this.logo,
    required this.cardNumberMasked,
    required this.holderName,
    required this.expiry,
    this.styleIndex,
    this.styleSeed,
  });

  static int resolveStyleIndex({int? index, String? seed}) {
    if (index != null) return index % styleCount;
    if (seed != null && seed.isNotEmpty) {
      return seed.hashCode.abs() % styleCount;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final fallbackSeed = '$name|$cardNumberMasked|$holderName|$expiry';
    final palette = _cyberpunkPalettes[
      resolveStyleIndex(index: styleIndex, seed: styleSeed ?? fallbackSeed)
    ];

    return Container(
      width: double.infinity,
      height: 200,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.gradientColors,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: palette.glowColor.withAlpha(140),
            blurRadius: 7,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: palette.glowColor.withAlpha(140),
            blurRadius: 7,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 50),
                Row(
                  children: [
                    Image.asset('assets/images/Chip.png', width: 44),
                    const SizedBox(width: 10),
                    Image.asset('assets/images/NFC.png', width: 20),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  cardNumberMasked,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'VALID\nTHRU',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 8,
                        height: 1.1,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      expiry,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  holderName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: IconTheme(
              data: const IconThemeData(
                size: 30, 
                color: Color.fromARGB(162, 255, 255, 255),
                opacity: 0.5),
              child: logo,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardPalette {
  final List<Color> gradientColors;
  final Color glowColor;

  const _CardPalette({required this.gradientColors, required this.glowColor});
}

const List<_CardPalette> _cyberpunkPalettes = [
  _CardPalette(
    gradientColors: [Color(0xFF151A3A), Color(0xFF1B2352), Color(0xFF2C1F4A)],
    glowColor: Color(0xFF4AA3FF),
  ),
  _CardPalette(
    gradientColors: [Color(0xFF131A35), Color(0xFF1A2D4E), Color(0xFF1B2642)],
    glowColor: Color(0xFF57D8C1),
  ),
  _CardPalette(
    gradientColors: [Color(0xFF17132E), Color(0xFF241A47), Color(0xFF2D1F3F)],
    glowColor: Color(0xFFB479FF),
  ),
  _CardPalette(
    gradientColors: [Color(0xFF141A30), Color(0xFF1C2040), Color(0xFF28204A)],
    glowColor: Color(0xFF6FA8FF),
  ),
  _CardPalette(
    gradientColors: [Color(0xFF1A1430), Color(0xFF241A3F), Color(0xFF1E2748)],
    glowColor: Color(0xFFE08CFF),
  ),
];
