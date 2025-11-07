// widgets/widget_models.dart
import 'package:flutter/material.dart';

abstract class WidgetModel {}

abstract class ButtonModelBase implements WidgetModel {
  String label = 'Button';
  Color? backgroundColor;
  Color? foregroundColor;
  IconData? icon;
  double borderRadius = 8;
  EdgeInsets padding = EdgeInsets.zero;
}

class ElevatedButtonModel extends ButtonModelBase {
  double elevation = 6;
}
