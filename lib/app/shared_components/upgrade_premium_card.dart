import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_management/app/constans/app_constants.dart';

class UpgradePremiumCard extends StatelessWidget {
  const UpgradePremiumCard({
    required this.onPressed,
    this.backgroundColor,
    super.key,
  });

  final Color? backgroundColor;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(kBorderRadius),
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: 150,
            maxWidth: 250,
            minHeight: 120,
            maxHeight: 180,
          ),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kBgSurface,
            borderRadius: BorderRadius.circular(kBorderRadius),
            border: const Border(
              left: BorderSide(color: kAccent, width: 3),
              top: BorderSide(color: kBorder, width: 1),
              right: BorderSide(color: kBorder, width: 1),
              bottom: BorderSide(color: kBorder, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "MEJORAR",
                style: GoogleFonts.dmSans(
                  color: kTextHi,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  letterSpacing: 0.08 * 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Acceso completo",
                style: GoogleFonts.dmSans(
                  color: kTextLo,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "\$10",
                style: GoogleFonts.ibmPlexMono(
                  color: kAccent,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              Text(
                "por mes",
                style: GoogleFonts.ibmPlexMono(
                  color: kTextLo,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
