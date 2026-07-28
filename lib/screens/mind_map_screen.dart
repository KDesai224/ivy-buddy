import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/concept_art.dart';
import '../widgets/pill_button.dart';

/// The drag-and-drop mind map: the child drags concept chips into the three
/// correct slots around a central "Photosynthesis" node to build the
/// plant-food map. Built entirely with Flutter's Draggable/DragTarget —
/// no external packages.
class MindMapScreen extends StatefulWidget {
  const MindMapScreen({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> {
  static const String _top = 'Sunlight';
  static const String _left = 'Water';
  static const String _right = 'Air';

  static const List<String> _chips = ['Sunlight', 'Water', 'Air', 'Soil', 'Sugar'];

  final Set<String> _placed = {};
  String? _hintMessage;

  bool get _allPlaced =>
      _placed.contains(_top) && _placed.contains(_left) && _placed.contains(_right);

  void _handleAccept(String slotAnswer, String data) {
    setState(() {
      _placed.add(slotAnswer);
      _hintMessage = null;
    });
  }

  void _handleReject() {
    setState(() {
      _hintMessage = "That one doesn't belong here";
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted && _hintMessage == "That one doesn't belong here") {
        setState(() => _hintMessage = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    return ScreenScaffold(
      eyebrow: 'Mind map · Plants',
      title: 'Build the plant-food map',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Slot(
                    answer: _top,
                    isTablet: isTablet,
                    filled: _placed.contains(_top),
                    onAccept: (data) => _handleAccept(_top, data),
                    onReject: _handleReject,
                  ),
                  SizedBox(height: isTablet ? 10 : 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _Slot(
                        answer: _left,
                        isTablet: isTablet,
                        filled: _placed.contains(_left),
                        onAccept: (data) => _handleAccept(_left, data),
                        onReject: _handleReject,
                      ),
                      SizedBox(width: isTablet ? 18 : 12),
                      _CenterNode(isTablet: isTablet),
                      SizedBox(width: isTablet ? 18 : 12),
                      _Slot(
                        answer: _right,
                        isTablet: isTablet,
                        filled: _placed.contains(_right),
                        onAccept: (data) => _handleAccept(_right, data),
                        onReject: _handleReject,
                      ),
                    ],
                  ),
                  SizedBox(height: isTablet ? 10 : 6),
                  SizedBox(
                    height: 18,
                    child: _hintMessage == null
                        ? null
                        : Text(
                            _hintMessage!,
                            style: AppTypography.body(color: AppColors.coral),
                          ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: isTablet ? 14 : 8),
          SoftCard(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 20 : 14, vertical: isTablet ? 14 : 10),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (final label in _chips)
                  if (!_placed.contains(label)) _ConceptChip(label: label),
              ],
            ),
          ),
          SizedBox(height: isTablet ? 14 : 10),
          PillButton(
            label: _allPlaced ? 'Great map — continue  →' : 'Drop all 3 into place',
            onPressed: _allPlaced ? widget.onNext : null,
            variant: _allPlaced ? PillVariant.green : PillVariant.disabled,
          ),
        ],
      ),
    );
  }
}

class _CenterNode extends StatelessWidget {
  const _CenterNode({required this.isTablet});

  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final double size = isTablet ? 150 : 110;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryGreen,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConceptImage(concept: 'photosynthesis', size: isTablet ? 46 : 34),
          const SizedBox(height: 4),
          Text(
            'PHOTOSYNTHESIS',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.button(color: AppColors.surface)
                .copyWith(fontSize: isTablet ? 15 : 12),
          ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.answer,
    required this.isTablet,
    required this.filled,
    required this.onAccept,
    required this.onReject,
  });

  final String answer;
  final bool isTablet;
  final bool filled;
  final ValueChanged<String> onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final double w = isTablet ? 120 : 96;
    final double h = 64;

    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => details.data == answer,
      onAcceptWithDetails: (details) => onAccept(details.data),
      onLeave: (data) {
        if (data != null && data != answer) onReject();
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: w,
          height: h,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: filled ? AppColors.mintBg : AppColors.mintBgLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: filled ? AppColors.primaryGreen : AppColors.border,
              width: filled ? 2 : 1.5,
            ),
          ),
          child: filled
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConceptImage(
                      concept: answer,
                      size: 22,
                      fallback: const Icon(
                        Icons.check_circle,
                        color: AppColors.primaryGreenDark,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        answer,
                        style: AppTypography.bodyStrong(color: AppColors.primaryGreenDark)
                            .copyWith(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Text(
                  '$answer?',
                  style: AppTypography.body(color: AppColors.inkMuted).copyWith(fontSize: 12),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
        );
      },
    );
  }
}

class _ConceptChip extends StatelessWidget {
  const _ConceptChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final chipDecoration = BoxDecoration(
      color: AppColors.mintBg,
      borderRadius: BorderRadius.circular(999),
    );
    final chipChild = Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConceptImage(concept: label, size: 24),
          const SizedBox(width: 8),
          Text(label, style: AppTypography.button(color: AppColors.primaryGreenDark)),
        ],
      ),
    );

    return Draggable<String>(
      data: label,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.08,
          child: DecoratedBox(
            decoration: chipDecoration.copyWith(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: chipChild,
          ),
        ),
      ),
      childWhenDragging: DecoratedBox(
        decoration: chipDecoration.copyWith(color: AppColors.mintBg.withValues(alpha: 0.35)),
        child: Opacity(opacity: 0.35, child: chipChild),
      ),
      child: DecoratedBox(
        decoration: chipDecoration,
        child: chipChild,
      ),
    );
  }
}
