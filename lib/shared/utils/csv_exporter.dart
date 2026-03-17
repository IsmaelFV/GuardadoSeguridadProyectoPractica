import '../../features/reports/data/models/project_report.dart';

import '../../features/reports/data/models/user_report.dart';



/// Utilidad para exportar reportes de tiempo a formato CSV.

///

/// Genera cadenas CSV válidas con separador por comas y valores entrecomillados

/// cuando contienen comas o saltos de línea (RFC 4180).

class CsvExporter {

  /// Exporta un [ProjectReport] a una cadena CSV.

  static String exportProjectReport(ProjectReport report) {

    final StringBuffer buffer = StringBuffer();



    // Cabecera de resumen

    buffer.writeln('Reporte de Proyecto');

    buffer.writeln(

      'Proyecto,Total Horas,Total Entradas',

    );

    buffer.writeln(

      '${_escape(report.projectName)},'

      '${report.formattedTotalTime},'

      '${report.totalEntries}',

    );

    buffer.writeln();



    // Desglose por tarea

    buffer.writeln('Desglose por Tarea');

    buffer.writeln('Tarea,Estado,Horas,Entradas');



    for (final TaskTimeBreakdown task in report.taskBreakdown) {

      buffer.writeln(

        '${_escape(task.taskTitle)},'

        '${_escape(task.taskStatus)},'

        '${task.formattedTime},'

        '${task.entryCount}',

      );

    }



    return buffer.toString();

  }



  /// Exporta un [UserReport] a una cadena CSV.

  static String exportUserReport(UserReport report) {

    final StringBuffer buffer = StringBuffer();



    // Cabecera de resumen

    buffer.writeln('Reporte de Usuario');

    buffer.writeln(

      'Usuario,Total Horas,Total Entradas',

    );

    buffer.writeln(

      '${_escape(report.userEmail)},'

      '${report.formattedTotalTime},'

      '${report.totalEntries}',

    );

    buffer.writeln();



    // Desglose por proyecto

    buffer.writeln('Desglose por Proyecto');

    buffer.writeln('Proyecto,Horas,Entradas');



    for (final ProjectTimeBreakdown project in report.projectBreakdown) {

      buffer.writeln(

        '${_escape(project.projectName)},'

        '${project.formattedTime},'

        '${project.entryCount}',

      );

    }



    return buffer.toString();

  }



  /// Escapa un valor para CSV: lo entrecomilla si contiene comas,

  /// comillas dobles o saltos de línea. Las comillas internas se duplican.

  static String _escape(String value) {

    if (value.contains(',') ||

        value.contains('"') ||

        value.contains('\n')) {

      return '"${value.replaceAll('"', '""')}"';

    }

    return value;

  }

}

