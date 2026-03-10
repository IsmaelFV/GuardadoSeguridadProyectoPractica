import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:project_management/app/constans/app_constants.dart';

class TodayText extends StatelessWidget {
  const TodayText({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "HOY",
            style: GoogleFonts.dmSans(
              color: kTextLo,
              fontSize: 10,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.08 * 10,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat.yMMMEd('es').format(DateTime.now()),
            style: GoogleFonts.ibmPlexMono(
              color: kTextMid,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
