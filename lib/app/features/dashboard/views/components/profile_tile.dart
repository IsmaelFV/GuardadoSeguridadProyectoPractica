part of dashboard;

class _ProfilTile extends StatelessWidget {
  const _ProfilTile({
    required this.data,
    required this.onPressedNotification,
  });

  final _Profile data;
  final Function() onPressedNotification;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.all(0),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: kBorder, width: 1),
        ),
        child: CircleAvatar(
          backgroundImage: data.photo,
          backgroundColor: kBgRaised,
        ),
      ),
      title: Text(
        data.name,
        style: GoogleFonts.dmSans(
          fontSize: 14,
          color: kTextHi,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        data.email,
        style: GoogleFonts.ibmPlexMono(
          fontSize: 11,
          color: kTextLo,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        onPressed: onPressedNotification,
        icon: const Icon(EvaIcons.bellOutline, color: kTextMid, size: 20),
        tooltip: "notificaciones",
      ),
    );
  }
}
