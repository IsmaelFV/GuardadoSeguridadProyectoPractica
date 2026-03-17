import 'package:flutter/material.dart';



import '../../../../config/theme/app_tokens.dart';



/// Tarjeta compacta que muestra una métrica del dashboard con icono,

/// valor destacado y etiqueta descriptiva.

class StatsCard extends StatelessWidget {

  const StatsCard({

    required this.icon,

    required this.label,

    required this.value,

    this.color,

    super.key,

  });



  final IconData icon;

  final String label;

  final String value;

  final Color? color;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    final Color cardColor = color ?? colors.accent;



    return Container(

      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        mainAxisSize: MainAxisSize.min,

        children: <Widget>[

          Container(

            padding: const EdgeInsets.all(AppSpacing.sm),

            decoration: BoxDecoration(

              color: cardColor.withOpacity(0.12),

              borderRadius: AppRadius.pill,

            ),

            child: Icon(icon, size: 20, color: cardColor),

          ),

          const SizedBox(height: AppSpacing.md),

          Text(

            value,

            style: Theme.of(context)

                .textTheme

                .headlineMedium

                ?.copyWith(color: colors.textPrimary),

          ),

          const SizedBox(height: AppSpacing.xs),

          Text(

            label,

            style: Theme.of(context)

                .textTheme

                .bodySmall

                ?.copyWith(color: colors.textMuted),

          ),

        ],

      ),

    );

  }

}

