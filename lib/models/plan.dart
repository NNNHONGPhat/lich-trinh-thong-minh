enum PlanKind { travel, daily }

enum ItemKind { activity, meal, fixed }

/// postponed = người dùng bấm "Nhắc lại ngày mai" (không tính là không thích).
enum ItemStatus { planned, done, skipped, postponed }

/// Một mục trong lịch trình (một điểm tham quan, một bữa ăn, một việc).
class PlanItem {
  const PlanItem({
    required this.id,
    required this.dayIndex,
    required this.startMinute,
    required this.endMinute,
    required this.title,
    required this.category,
    this.kind = ItemKind.activity,
    this.refId,
    this.note = '',
    this.status = ItemStatus.planned,
    this.rating,
    this.cost = 0,
    this.mapsQuery,
    this.priceVerified = false,
    this.costKnown = true,
  });

  final String id;
  final int dayIndex;
  final int startMinute;
  final int endMinute;
  final String title;
  final String category;
  final ItemKind kind;

  /// id của Place (du lịch) hoặc DailyTask (hằng ngày).
  final String? refId;

  /// Lý do được gợi ý, hiển thị cho người dùng.
  final String note;
  final ItemStatus status;
  final int? rating;
  final int cost;

  /// Chuỗi tìm kiếm Google Maps (tên + thành phố) để chỉ đường; null = không phải địa điểm.
  final String? mapsQuery;

  /// Giá đã được xác minh từ nguồn chính thức; false = giá ước tính.
  final bool priceVerified;

  /// false = địa danh chưa có thông tin giá (không hiển thị "Miễn phí").
  final bool costKnown;

  /// Mục có thể phản hồi (làm / bỏ qua / đánh giá) để app học thói quen.
  bool get isLearnable => kind != ItemKind.meal;

  PlanItem copyWith({ItemStatus? status, int? Function()? rating, int? startMinute, int? endMinute}) => PlanItem(
        id: id,
        dayIndex: dayIndex,
        startMinute: startMinute ?? this.startMinute,
        endMinute: endMinute ?? this.endMinute,
        title: title,
        category: category,
        kind: kind,
        refId: refId,
        note: note,
        status: status ?? this.status,
        rating: rating != null ? rating() : this.rating,
        cost: cost,
        mapsQuery: mapsQuery,
        priceVerified: priceVerified,
        costKnown: costKnown,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'day_index': dayIndex,
        'start_minute': startMinute,
        'end_minute': endMinute,
        'title': title,
        'category': category,
        'kind': kind.name,
        'ref_id': refId,
        'note': note,
        'status': status.name,
        'rating': rating,
        'cost': cost,
        'maps_query': mapsQuery,
        'price_verified': priceVerified,
        'cost_known': costKnown,
      };

  factory PlanItem.fromJson(Map<String, dynamic> j) => PlanItem(
        id: j['id'] as String,
        dayIndex: j['day_index'] as int? ?? 0,
        startMinute: j['start_minute'] as int,
        endMinute: j['end_minute'] as int,
        title: j['title'] as String,
        category: j['category'] as String,
        kind: ItemKind.values.asNameMap()[j['kind']] ?? ItemKind.activity,
        refId: j['ref_id'] as String?,
        note: j['note'] as String? ?? '',
        status: ItemStatus.values.asNameMap()[j['status']] ?? ItemStatus.planned,
        rating: j['rating'] as int?,
        cost: j['cost'] as int? ?? 0,
        mapsQuery: j['maps_query'] as String?,
        priceVerified: j['price_verified'] as bool? ?? false,
        costKnown: j['cost_known'] as bool? ?? true,
      );
}

class Plan {
  const Plan({
    required this.id,
    required this.kind,
    required this.title,
    required this.startDate,
    required this.items,
    required this.createdAt,
    this.days = 1,
    this.city,
    this.unscheduled = const [],
    this.budget,
  });

  final String id;
  final PlanKind kind;
  final String title;
  final DateTime startDate;
  final int days;
  final String? city;
  final List<PlanItem> items;
  final DateTime createdAt;

  /// Tên các việc không xếp được vào lịch (chỉ dùng cho lịch hằng ngày).
  final List<String> unscheduled;

  /// Tổng ngân sách cả chuyến (VND) người dùng nhập; null = không theo dõi chi phí.
  final int? budget;

  /// Ngân sách chia đều cho mỗi ngày.
  int? get budgetPerDay => budget == null ? null : budget! ~/ (days < 1 ? 1 : days);

  List<PlanItem> itemsForDay(int day) =>
      items.where((i) => i.dayIndex == day).toList()
        ..sort((a, b) => a.startMinute.compareTo(b.startMinute));

  int get totalCost => items.fold(0, (s, i) => s + i.cost);

  Plan copyWith({List<PlanItem>? items, int? budget, String? title}) => Plan(
        id: id,
        kind: kind,
        title: title ?? this.title,
        startDate: startDate,
        days: days,
        city: city,
        items: items ?? this.items,
        createdAt: createdAt,
        unscheduled: unscheduled,
        budget: budget ?? this.budget,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'start_date': startDate.toIso8601String().substring(0, 10),
        'days': days,
        'city': city,
        'items': items.map((i) => i.toJson()).toList(),
        'unscheduled': unscheduled,
        'created_at': createdAt.toIso8601String(),
        if (budget != null) 'budget': budget,
      };

  factory Plan.fromJson(Map<String, dynamic> j) => Plan(
        id: j['id'] as String,
        kind: PlanKind.values.asNameMap()[j['kind']] ?? PlanKind.travel,
        title: j['title'] as String,
        startDate: DateTime.parse(j['start_date'] as String),
        days: j['days'] as int? ?? 1,
        city: j['city'] as String?,
        items: ((j['items'] as List?) ?? const [])
            .map((e) => PlanItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        unscheduled: ((j['unscheduled'] as List?) ?? const []).cast<String>(),
        createdAt: DateTime.parse(j['created_at'] as String),
        budget: (j['budget'] as num?)?.toInt(),
      );
}
