part of app_helpers;

extension TaskTypeExtension on TaskType {
  Color getColor() {
    switch (this) {
      case TaskType.done:
        return kDoneColor;
      case TaskType.inProgress:
        return kProgressColor;
      default:
        return kTodoColor;
    }
  }

  String toStringValue() {
    switch (this) {
      case TaskType.done:
        return "HECHO";
      case TaskType.inProgress:
        return "EN PROGRESO";
      default:
        return "PENDIENTE";
    }
  }
}
