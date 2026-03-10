import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project_management/app/constans/app_constants.dart';

class SelectionButtonData {
  final IconData activeIcon;
  final IconData icon;
  final String label;
  final int? totalNotif;

  SelectionButtonData({
    required this.activeIcon,
    required this.icon,
    required this.label,
    this.totalNotif,
  });
}

class SelectionButton extends StatefulWidget {
  const SelectionButton({
    this.initialSelected = 0,
    required this.data,
    required this.onSelected,
    super.key,
  });

  final int initialSelected;
  final List<SelectionButtonData> data;
  final Function(int index, SelectionButtonData value) onSelected;

  @override
  State<SelectionButton> createState() => _SelectionButtonState();
}

class _SelectionButtonState extends State<SelectionButton> {
  late int selected;

  @override
  void initState() {
    super.initState();
    selected = widget.initialSelected;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.data.asMap().entries.map((e) {
        final index = e.key;
        final data = e.value;

        return _Button(
          selected: selected == index,
          onPressed: () {
            widget.onSelected(index, data);
            setState(() {
              selected = index;
            });
          },
          data: data,
        );
      }).toList(),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({
    required this.selected,
    required this.data,
    required this.onPressed,
  });

  final bool selected;
  final SelectionButtonData data;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: selected ? kAccent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? data.activeIcon : data.icon,
                size: 18,
                color: selected ? kTextHi : kTextMid,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  data.label.toUpperCase(),
                  style: GoogleFonts.dmSans(
                    color: selected ? kTextHi : kTextMid,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.08 * 14,
                    fontSize: 12,
                  ),
                ),
              ),
              if (data.totalNotif != null && data.totalNotif! > 0)
                Text(
                  "${data.totalNotif}",
                  style: GoogleFonts.ibmPlexMono(
                    color: kTextLo,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
