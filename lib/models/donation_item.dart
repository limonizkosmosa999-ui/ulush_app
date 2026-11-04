enum DonationStatus {
  videoReady,
  waitingForVideo,
  fundraiserInProgress,
}

class DonationItem {
  final String id;
  final String title;
  final String amount;
  final String imagePath;
  final DonationStatus status;
  final String? videoId;
  final String? fundraiserId;

  const DonationItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.imagePath,
    required this.status,
    this.videoId,
    this.fundraiserId,
  });
}
