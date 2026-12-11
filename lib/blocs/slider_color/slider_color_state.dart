import 'package:equatable/equatable.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hsluv/hsluvcolor.dart';

@immutable
abstract class const SliderColorState() extends Equatable;

class const SliderColorLoading() extends SliderColorState {
  @override
  String toString() => 'BlindColorsLoading state';

  @override
  List<Object> get props => [];
}

class const SliderColorLoaded(
  final HSVColor hsvColor,
  final Color rgbColor,
  final HSLuvColor hsluvColor, [
  final bool updateTextField = false,
]) extends SliderColorState {
  @override
  String toString() => 'SliderColorLoaded $rgbColor';

  @override
  List<Object> get props => [hsvColor, rgbColor, hsluvColor, updateTextField];
}
