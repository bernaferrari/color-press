import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:hsluv/hsluvcolor.dart';

import '../../util/calculate_contrast.dart';

class RgbHSLuvTuple(final Color rgbColor, final HSLuvColor hsluvColor) {}

class const RgbHSLuvTupleWithContrast({
  required final Color rgbColor,
  required final HSLuvColor hsluvColor,
  required final Color againstColor,
}) extends Equatable {
  double get contrast => calculateContrast(rgbColor, againstColor);

  @override
  List<Object?> get props => [rgbColor, hsluvColor, contrast];
}
