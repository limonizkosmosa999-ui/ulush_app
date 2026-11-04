/// Позиция в прозрачном чеке расходов.
class ReceiptLineItem {
  final String title;
  final String cost;

  const ReceiptLineItem({
    required this.title,
    required this.cost,
  });
}

/// Модель видео-отчета в ленте Global Feed.
class FeedVideoItem {
  final String id;
  final String channelId;
  final String tag;
  final String duration;
  final String videoThumbnail;
  final String authorName;
  final String? authorAvatar;
  final String description;
  final String receiptAmount;
  final String? reportTitle;
  final String? campaignTotalText;
  final int? participantCount;
  final String? foundationName;
  final List<ReceiptLineItem> receiptBreakdown;
  final int likesCount;
  final bool isLiked;
  final bool isPlaying;

  const FeedVideoItem({
    required this.id,
    required this.channelId,
    required this.tag,
    required this.duration,
    required this.videoThumbnail,
    required this.authorName,
    this.authorAvatar,
    required this.description,
    required this.receiptAmount,
    this.reportTitle,
    this.campaignTotalText,
    this.participantCount,
    this.foundationName,
    this.receiptBreakdown = const [],
    this.likesCount = 24,
    this.isLiked = false,
    this.isPlaying = false,
  });

  FeedVideoItem copyWith({
    String? id,
    String? channelId,
    String? tag,
    String? duration,
    String? videoThumbnail,
    String? authorName,
    String? authorAvatar,
    String? description,
    String? receiptAmount,
    String? reportTitle,
    String? campaignTotalText,
    int? participantCount,
    String? foundationName,
    List<ReceiptLineItem>? receiptBreakdown,
    int? likesCount,
    bool? isLiked,
    bool? isPlaying,
  }) {
    return FeedVideoItem(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      tag: tag ?? this.tag,
      duration: duration ?? this.duration,
      videoThumbnail: videoThumbnail ?? this.videoThumbnail,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      description: description ?? this.description,
      receiptAmount: receiptAmount ?? this.receiptAmount,
      reportTitle: reportTitle ?? this.reportTitle,
      campaignTotalText: campaignTotalText ?? this.campaignTotalText,
      participantCount: participantCount ?? this.participantCount,
      foundationName: foundationName ?? this.foundationName,
      receiptBreakdown: receiptBreakdown ?? this.receiptBreakdown,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}
