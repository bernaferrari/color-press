import 'package:equatable/equatable.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

@immutable
abstract class const SliderColorEvent() extends Equatable;

class const MoveColor(final Color color, final bool updateTextField) extends SliderColorEvent {
  @override
  String toString() => "MoveColor... $color";

  @override
  List<Object> get props => [color, updateTextField];
}

class const MoveRGB(final int r, final int g, final int b) extends SliderColorEvent {
  @override
  String toString() => "MoveRGB...";

  @override
  List<Object> get props => [r, g, b];
}

class const MoveHSV(final double h, final double s, final double v) extends SliderColorEvent {
  this : super();

  @override
  String toString() => "MoveHSV...";

  @override
  List<Object> get props => [h, s, v];
}

class const MoveHSLuv(final double h, final double s, final double l) extends SliderColorEvent {
  this : super();

  @override
  String toString() => "MoveHSLuv...";

  @override
  List<Object> get props => [h, s, l];
}
