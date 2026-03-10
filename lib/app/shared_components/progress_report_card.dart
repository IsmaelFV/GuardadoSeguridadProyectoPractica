import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:project_management/app/constans/app_constants.dart';

class ProgressReportCardData {
  final double percent;
  final String title;
  final int task;
  final int doneTask;
  final int undoneTask;

  const ProgressReportCardData({
    required this.percent,
    required this.title,
    required this.task,
    required this.doneTask,
    required this.undoneTask,
  });
}

class ProgressReportCard extends StatelessWidget {
  const ProgressReportCard({
    required this.data,
    super.key,
  });

  final ProgressReportCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kSpacing),
      height: 200,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  data.title.toUpperCase(),
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700,
                    color: kTextHi,
                    fontSize: 14,
                    letterSpacing: 0.08 * 14,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "${data.task} Tareas / ${data.doneTask} Hechas / ${data.undoneTask} Pendientes",
                  style: GoogleFonts.ibmPlexMono(
                    color: kTextMid,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _Indicator(percent: data.percent),
        ],
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    return CircularPercentIndicator(
      radius: 55,
      lineWidth: 6,
      percent: percent,
      circularStrokeCap: CircularStrokeCap.butt,
      center: Text(
        "${(percent * 100).toInt()}%",
        style: GoogleFonts.ibmPlexMono(
          fontWeight: FontWeight.w700,
          color: kTextHi,
          fontSize: 18,
        ),
      ),
      progressColor: kAccent,
      backgroundColor: kBorder,
    );
  }
}
