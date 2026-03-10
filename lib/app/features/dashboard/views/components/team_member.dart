part of dashboard;

class _TeamMember extends StatelessWidget {
  const _TeamMember({
    required this.totalMember,
    required this.onPressedAdd,
  });

  final int totalMember;
  final Function() onPressedAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "EQUIPO",
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w500,
            color: kTextHi,
            fontSize: 13,
            letterSpacing: 0.08 * 13,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          "($totalMember)",
          style: GoogleFonts.ibmPlexMono(
            color: kTextLo,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onPressedAdd,
          icon: const Icon(EvaIcons.plus, color: kTextMid, size: 18),
          tooltip: "añadir miembro",
        ),
      ],
    );
  }
}
