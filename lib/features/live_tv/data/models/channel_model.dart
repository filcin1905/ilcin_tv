class ChannelModel {
  final String streamId;
  final String name;
  final String? categoryId;
  final String? streamIcon;

  ChannelModel({
    required this.streamId,
    required this.name,
    this.categoryId,
    this.streamIcon,
  });

  factory ChannelModel.fromJson(Map<String, dynamic> json) {
    return ChannelModel(
      streamId: (json['stream_id'] ?? json['id'])?.toString() ?? '',
      name: (json['name'] ?? json['title'])?.toString() ?? 'Kanal',
      categoryId: (json['category_id'] ?? json['category_ids'])?.toString(),
      streamIcon: json['stream_icon']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stream_id': streamId,
      'name': name,
      'category_id': categoryId,
      'stream_icon': streamIcon,
    };
  }
}