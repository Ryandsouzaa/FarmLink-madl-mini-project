class FarmerProfileData {
  const FarmerProfileData({
    required this.fullName,
    required this.farmName,
    required this.location,
    required this.avatarUrl,
    required this.description,
    required this.badges,
  });

  final String fullName;
  final String farmName;
  final String location;
  final String avatarUrl;
  final String description;
  final List<String> badges;
}
