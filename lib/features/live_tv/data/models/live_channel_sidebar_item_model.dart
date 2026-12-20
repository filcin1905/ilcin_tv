
class LiveChannelSidebarItemModel {
  final String id;
  final String name;
  final String? badgeText;

  const LiveChannelSidebarItemModel({
    required this.id,
    required this.name,
    this.badgeText,
  });
}