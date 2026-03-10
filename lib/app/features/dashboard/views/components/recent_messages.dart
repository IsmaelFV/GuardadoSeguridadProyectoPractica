part of dashboard;

class _RecentMessages extends StatelessWidget {
  const _RecentMessages({
    required this.onPressedMore,
  });

  final Function() onPressedMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "MENSAJES RECIENTES",
          style: GoogleFonts.dmSans(
            color: kTextHi,
            fontWeight: FontWeight.w500,
            fontSize: 13,
            letterSpacing: 0.08 * 13,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onPressedMore,
          icon: const Icon(EvaIcons.moreVertical, color: kTextLo, size: 18),
          tooltip: "más",
        ),
      ],
    );
  }
}
