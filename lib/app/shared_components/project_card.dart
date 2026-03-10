import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:project_management/app/constans/app_constants.dart';

class ProjectCardData {
  final double percent;
  final ImageProvider projectImage;
  final String projectName;
  final DateTime releaseTime;

  const ProjectCardData({
    required this.projectImage,
    required this.projectName,
    required this.releaseTime,
    required this.percent,
  });
}

class ProjectCard extends StatelessWidget {
  const ProjectCard({
    required this.data,
    super.key,
  });

  final ProjectCardData data;

  @override
  Widget build(BuildContext context) {
    // Get initials from project name
    final initials = data.projectName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Square initials box instead of circular image
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: kBgRaised,
            borderRadius: BorderRadius.circular(kBorderRadius),
            border: Border.all(color: kBorder, width: 1),
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: GoogleFonts.ibmPlexMono(
              color: kTextHi,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.projectName,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: kTextHi,
                  letterSpacing: 0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat.yMMMd().format(data.releaseTime),
                style: GoogleFonts.ibmPlexMono(
                  fontSize: 11,
                  color: kTextLo,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
