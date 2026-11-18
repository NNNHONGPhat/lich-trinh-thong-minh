import 'plan.dart';

enum FeedbackAction { done, skipped, rated }

/// Một lần người dùng phản hồi một mục trong lịch: nguồn dữ liệu để học thói quen.
class FeedbackEvent {
  const FeedbackEvent({
    required this.id,
    required this.mode,
    required this.category,
    required this.startMinute,
    required this.action,
    required this.createdAt,
    this.rating,
    this.refId,
  });

  final String id;
  final PlanKind mode;
  final String category;
  final int startMinute;
  final FeedbackAction action;
  final int? rating;
  final String? refId;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'category': category,
        'start_minute': startMinute,
        'action': action.name,
        'rating': rating,
        'ref_id': refId,
        'created_at': createdAt.toIso8601String(),
      };

  factory FeedbackEvent.fromJson(Map<String, dynamic> j) => FeedbackEvent(
        id: j['id'] as String,
        mode: PlanKind.values.asNameMap()[j['mode']] ?? PlanKind.daily,
        category: j['category'] as String,
        startMinute: j['start_minute'] as int,
        action: FeedbackAction.values.asNameMap()[j['action']] ?? FeedbackAction.done,
        rating: j['rating'] as int?,
        refId: j['ref_id'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}
