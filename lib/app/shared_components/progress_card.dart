import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_management/app/constans/app_constants.dart';

class ProgressCardData {
  final int totalUndone;
  final int totalTaskInProress;

  const ProgressCardData({
    required this.totalUndone,
    required this.totalTaskInProress,
  });
}

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.data,
    required this.onPressedCheck,
    super.key,
  });

  final ProgressCardData data;
  final Function() onPressedCheck;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kSpacing),
      decoration: BoxDecoration(
        color: kBgSurface,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: kBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${data.totalUndone}",
            style: GoogleFonts.ibmPlexMono(
              color: kAccent,
              fontSize: 48,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "TAREAS PENDIENTES",
            style: GoogleFonts.dmSans(
              color: kTextMid,
              fontSize: 11,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.08 * 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "${data.totalTaskInProress} en progreso",
            style: GoogleFonts.ibmPlexMono(
              color: kTextLo,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: kSpacing),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressedCheck,
              style: ElevatedButton.styleFrom(
                backgroundColor: kAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                "REVISAR",
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: 0.08 * 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
