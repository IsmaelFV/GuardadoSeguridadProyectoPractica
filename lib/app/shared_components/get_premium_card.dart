import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_management/app/constans/app_constants.dart';

class GetPremiumCard extends StatelessWidget {
  const GetPremiumCard({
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
            minWidth: 250,
            maxWidth: 350,
            minHeight: 160,
            maxHeight: 180,
          ),
          padding: const EdgeInsets.all(kSpacing),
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
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "OBTENER PREMIUM",
                style: GoogleFonts.dmSans(
                  color: kTextHi,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: 0.08 * 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Desbloquea acceso completo para tu equipo",
                style: GoogleFonts.dmSans(
                  color: kTextMid,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "\$10",
                style: GoogleFonts.ibmPlexMono(
                  color: kAccent,
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                ),
              ),
              Text(
                "por mes",
                style: GoogleFonts.ibmPlexMono(
                  color: kTextLo,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
