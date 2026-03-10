part of dashboard;

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({
    required this.onSelected,
    this.axis = Axis.horizontal,
  });

  final Function(TaskType? task) onSelected;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final Rx<TaskType?> task = Rx(null);

    return Obx(
      () => (axis == Axis.horizontal)
          ? Row(
              children: [
                Text(
                  "RESUMEN DE TAREAS",
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w500,
                    color: kTextHi,
                    fontSize: 14,
                    letterSpacing: 0.08 * 14,
                  ),
                ),
                const Spacer(),
                ..._listButton(
                  task: task.value,
                  onSelected: (value) {
                    task.value = value;
                    onSelected(value);
                  },
                )
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "RESUMEN DE TAREAS",
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w500,
                    color: kTextHi,
                    fontSize: 14,
                    letterSpacing: 0.08 * 14,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _listButton(
                      task: task.value,
                      onSelected: (value) {
                        task.value = value;
                        onSelected(value);
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _listButton({
    required TaskType? task,
    required Function(TaskType? value) onSelected,
  }) {
    return [
      _button(
        selected: task == null,
        label: "TODAS",
        onPressed: () => onSelected(null),
      ),
      _button(
        selected: task == TaskType.todo,
        label: "PENDIENTE",
        onPressed: () => onSelected(TaskType.todo),
      ),
      _button(
        selected: task == TaskType.inProgress,
        label: "EN PROGRESO",
        onPressed: () => onSelected(TaskType.inProgress),
      ),
      _button(
        selected: task == TaskType.done,
        label: "HECHO",
        onPressed: () => onSelected(TaskType.done),
      ),
    ];
  }

  Widget _button({
    required bool selected,
    required String label,
    required Function() onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? kBgRaised : Colors.transparent,
          foregroundColor: selected ? kTextHi : kTextLo,
          side: BorderSide(
            color: selected ? kBorderActive : kBorder,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        child: Text(
          label,
          style: GoogleFonts.ibmPlexMono(
            fontSize: 10,
            letterSpacing: 0.1 * 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
