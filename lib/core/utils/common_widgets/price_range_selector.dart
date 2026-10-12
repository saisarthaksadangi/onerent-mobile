import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_style.dart';
import '../translate.dart';
import '../../extensions/workspace.dart';
import '../../../presentation/cubits/user/search/search_variable_cubit.dart';
import 'common_helpers.dart';

class PriceRangeSelector extends StatefulWidget {
  final double minValue;
  final double maxValue;
  final Function(double, double)? onChanged;

  const PriceRangeSelector({
    super.key,
    this.minValue = 0,
    this.maxValue = 50000,
    this.onChanged,
  });

  @override
  State<PriceRangeSelector> createState() => _PriceRangeSelectorState();
}

class _PriceRangeSelectorState extends State<PriceRangeSelector> {
  late RangeValues currentRangeValues;

  RangeValues _normalizeRange(double start, double end) {
    final double lowerBound =
        widget.minValue <= widget.maxValue ? widget.minValue : widget.maxValue;
    final double upperBound =
        widget.minValue <= widget.maxValue ? widget.maxValue : widget.minValue;

    double normalizedStart = start.isFinite ? start : lowerBound;
    double normalizedEnd = end.isFinite ? end : upperBound;

    normalizedStart = normalizedStart.clamp(lowerBound, upperBound).toDouble();
    normalizedEnd = normalizedEnd.clamp(lowerBound, upperBound).toDouble();

    if (normalizedStart > normalizedEnd) {
      final double temp = normalizedStart;
      normalizedStart = normalizedEnd;
      normalizedEnd = temp;
    }

    return RangeValues(normalizedStart, normalizedEnd);
  }

  @override
  void initState() {
    super.initState();
    // 🔹 Check if Cubit has previous selected range
    final cubit = context.read<SearchVariablesCubit>();
    double start = cubit.state.minPrice?.toDouble() ?? widget.minValue;
    double end = cubit.state.maxPrice?.toDouble() ?? widget.maxValue;
    currentRangeValues = _normalizeRange(start, end);
  }

  @override
  void didUpdateWidget(covariant PriceRangeSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (isClear) {
      resetRange();
      return;
    }

    if (oldWidget.minValue != widget.minValue ||
        oldWidget.maxValue != widget.maxValue) {
      setState(() {
        currentRangeValues =
            _normalizeRange(currentRangeValues.start, currentRangeValues.end);
      });
    }
  }

  void resetRange() {
    setState(() {
      currentRangeValues = _normalizeRange(widget.minValue, widget.maxValue);
      widget.onChanged?.call(currentRangeValues.start, currentRangeValues.end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final double minBound =
        widget.minValue <= widget.maxValue ? widget.minValue : widget.maxValue;
    final double maxBound =
        widget.minValue <= widget.maxValue ? widget.maxValue : widget.minValue;
    final double rangeSpan = maxBound - minBound;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Price Range".translate(context),
          style: plusJakartaBold(context),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "${"Min".translate(context)}: ${currentRangeValues.start.toInt()}",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "${"Max".translate(context)}: ${currentRangeValues.end.toInt()}",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 8,
            activeTrackColor: getColorBasedOnActiveModuleId(),
            inactiveTrackColor:
                getColorBasedOnActiveModuleId().withValues(alpha: 0.3),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
            thumbColor: getColorBasedOnActiveModuleId(),
            overlayColor:
                getColorBasedOnActiveModuleId().withValues(alpha: 0.2),
            valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
            valueIndicatorColor: getColorBasedOnActiveModuleId(),
            valueIndicatorTextStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          child: RangeSlider(
            values: currentRangeValues,
            min: minBound,
            max: maxBound,
            divisions: rangeSpan >= 100 ? (rangeSpan ~/ 100).toInt() : null,
            labels: RangeLabels(
              currentRangeValues.start.toInt().toString(),
              currentRangeValues.end.toInt().toString(),
            ),
            onChanged: (RangeValues values) {
              final normalizedValues =
                  _normalizeRange(values.start, values.end);
              setState(() {
                currentRangeValues = normalizedValues;
              });
              widget.onChanged
                  ?.call(normalizedValues.start, normalizedValues.end);
            },
          ),
        ),
      ],
    );
  }
}
