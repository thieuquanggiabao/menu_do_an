class Food {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  Food({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  // Chuyển đổi từ DocumentSnapshot của Firebase sang Model
  factory Food.fromFirestore(String id, Map<String, dynamic> data) {
    return Food(
      id: id,
      name: data['name'] ?? 'Không có tên',
      description: data['description'] ?? 'Không có mô tả',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? 'https://via.placeholder.com/150',
    );
  }
}
