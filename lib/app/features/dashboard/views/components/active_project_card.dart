part of dashboard;

class _ActiveProjectCard extends StatelessWidget {
  const _ActiveProjectCard({
    required this.child,
    required this.onPressedSeeAll,
  });

  final Widget child;
  final Function() onPressedSeeAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kBgSurface,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: kBorder, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(kSpacing),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "MIS PROYECTOS ACTIVOS",
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w500,
                    color: kTextHi,
                    fontSize: 13,
                    letterSpacing: 0.08 * 13,
                  ),
                ),
                TextButton(
                  onPressed: onPressedSeeAll,
                  style: TextButton.styleFrom(
                    foregroundColor: kTextLo,
                  ),
                  child: Text(
                    "VER TODO",
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      letterSpacing: 0.08 * 11,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(color: kBorder, thickness: 1, height: kSpacing),
            const SizedBox(height: kSpacing / 2),
            child,
          ],
        ),
      ),
    );
  }
}
