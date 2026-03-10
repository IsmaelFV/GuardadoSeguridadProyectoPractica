import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_management/app/constans/app_constants.dart';

class ChattingCardData {
  final ImageProvider image;
  final bool isOnline;
  final String name;
  final String lastMessage;
  final bool isRead;
  final int totalUnread;

  const ChattingCardData({
    required this.image,
    required this.isOnline,
    required this.name,
    required this.lastMessage,
    required this.isRead,
    required this.totalUnread,
  });
}

class ChattingCard extends StatelessWidget {
  const ChattingCard({required this.data, required this.onPressed, super.key});

  final ChattingCardData data;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: kSpacing),
          leading: CircleAvatar(
            backgroundColor: kBgRaised,
            child: Icon(
              Icons.person,
              color: kTextLo,
              size: 20,
            ),
          ),
          title: Text(
            data.name,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: kTextHi,
              // Read/unread indicated by font weight only
              fontWeight: data.isRead ? FontWeight.w400 : FontWeight.w700,
            ),
          ),
          subtitle: Text(
            data.lastMessage,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: kTextLo,
              fontWeight: data.isRead ? FontWeight.w400 : FontWeight.w500,
            ),
          ),
          onTap: onPressed,
          // No colored badges; no check marks
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadius),
          ),
        ),
        const Divider(color: kBorder, height: 1),
      ],
    );
  }
}
