import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_management/app/constans/app_constants.dart';
import 'package:project_management/app/shared_components/list_profil_image.dart';
import 'package:project_management/app/utils/helpers/app_helpers.dart';

class TaskCardData {
  final String title;
  final int dueDay;
  final List<ImageProvider> profilContributors;
  final TaskType type;
  final int totalComments;
  final int totalContributors;

  const TaskCardData({
    required this.title,
    required this.dueDay,
    required this.totalComments,
    required this.totalContributors,
    required this.type,
    required this.profilContributors,
  });
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.data,
    required this.onPressedMore,
    required this.onPressedTask,
    required this.onPressedContributors,
    required this.onPressedComments,
    super.key,
  });

  final TaskCardData data;
  final Function() onPressedMore;
  final Function() onPressedTask;
  final Function() onPressedContributors;
  final Function() onPressedComments;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      decoration: BoxDecoration(
        color: kBgSurface,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: kBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    data.title,
                    style: GoogleFonts.dmSans(
                      color: kTextHi,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  iconSize: 18,
                  onPressed: onPressedMore,
                  icon: const Icon(Icons.more_vert_rounded, color: kTextLo),
                  splashRadius: 18,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              (data.dueDay < 0)
                  ? "Retrasado ${data.dueDay * -1}d"
                  : (data.dueDay > 1)
                      ? "Vence en ${data.dueDay}d"
                      : "Vence hoy",
              style: GoogleFonts.ibmPlexMono(
                color: kTextLo,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: kBgRaised,
                    borderRadius: BorderRadius.circular(kBorderRadius),
                    border: Border.all(
                      color: data.type.getColor(),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    data.type.toStringValue(),
                    style: GoogleFonts.ibmPlexMono(
                      color: data.type.getColor() == kTodoColor
                          ? kTextMid
                          : data.type.getColor(),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.1 * 10,
                    ),
                  ),
                ),
                ListProfilImage(
                  images: data.profilContributors,
                  onPressed: onPressedContributors,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Text(
              "${data.totalComments} · ${data.totalContributors}",
              style: GoogleFonts.ibmPlexMono(
                color: kTextLo,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
