import 'package:flutter/material.dart';
import 'package:myapp/widgets/widget_models.dart';

class WidgetRenderer extends StatelessWidget {
  final WidgetModel model;

  const WidgetRenderer({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    if (model is ElevatedButtonModel) {
      final elevatedButtonModel = model as ElevatedButtonModel;
      return ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: elevatedButtonModel.backgroundColor,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (elevatedButtonModel.icon != null)
              Icon(elevatedButtonModel.icon),
            if (elevatedButtonModel.icon != null && elevatedButtonModel.label != null)
              const SizedBox(width: 8),
            if (elevatedButtonModel.label != null)
              Text(elevatedButtonModel.label),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
