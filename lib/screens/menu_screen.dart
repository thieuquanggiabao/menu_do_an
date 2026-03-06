import 'package:flutter/material.dart';
import '../models/food_model.dart';
import '../services/food_service.dart';
import 'food_detail_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final FoodService _foodService = FoodService();
  List<Food> _allFoods = []; // Danh sách gốc từ Firebase
  List<Food> _filteredFoods = []; // Danh sách hiển thị khi tìm kiếm

  late Future<void> _initFetchTask;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  // Hàm load dữ liệu chính
  void _loadMenu() {
    setState(() {
      _initFetchTask = _fetchData();
    });
  }

  Future<void> _fetchData() async {
    final data = await _foodService.fetchMenu();
    _allFoods = data;
    _filteredFoods = data;
  }

  // Logic tìm kiếm món ăn
  void _onSearch(String query) {
    setState(() {
      _filteredFoods = _allFoods
          .where((f) => f.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  // Hàm xóa món ăn
  Future<void> _deleteFood(String id) async {
    await _foodService.deleteFood(id);
    _loadMenu(); // Tải lại danh sách sau khi xóa
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ĐỊNH DANH BẮT BUỘC: Thay đổi thông tin cá nhân tại đây
        title: const Text("TH3 - Thiều Quang Gia Bảo - 2351160507"),
        backgroundColor: Colors.orangeAccent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: "Tìm kiếm món ăn...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder(
        future: _initFetchTask,
        builder: (context, snapshot) {
          // 1. TRẠNG THÁI ĐANG TẢI (LOADING)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. TRẠNG THÁI LỖI (ERROR UI & RETRY)
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
                  const SizedBox(height: 10),
                  Text("Lỗi: ${snapshot.error}"),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loadMenu, // Nút Thử lại (Retry)
                    child: const Text("Thử lại"),
                  ),
                ],
              ),
            );
          }

          // 3. TRẠNG THÁI THÀNH CÔNG (SUCCESS)
          return RefreshIndicator(
            onRefresh: () async => _loadMenu(),
            child: _filteredFoods.isEmpty
                ? const Center(child: Text("Không tìm thấy món ăn nào"))
                : ListView.builder(
                    itemCount: _filteredFoods.length,
                    padding: const EdgeInsets.all(10),
                    itemBuilder: (context, index) {
                      final food = _filteredFoods[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          // Chức năng XEM CHI TIẾT
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FoodDetailScreen(food: food),
                              ),
                            );
                          },
                          leading: Hero(
                            tag: food.id, // Hiệu ứng Hero Animation
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                food.imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.fastfood),
                              ),
                            ),
                          ),
                          title: Text(
                            food.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${food.price.toStringAsFixed(0)} VNĐ",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Chức năng SỬA
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () => _showFoodDialog(food: food),
                              ),
                              // Chức năng XÓA
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _confirmDelete(food.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFoodDialog(), // Chức năng THÊM MỚI
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Dialog Thêm/Sửa món ăn
  void _showFoodDialog({Food? food}) {
    final nameCtrl = TextEditingController(text: food?.name);
    final priceCtrl = TextEditingController(text: food?.price.toString());
    final descCtrl = TextEditingController(text: food?.description);
    final imgCtrl = TextEditingController(text: food?.imageUrl);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(food == null ? "Thêm món mới" : "Cập nhật món ăn"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Tên món"),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: "Giá"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: "Mô tả"),
              ),
              TextField(
                controller: imgCtrl,
                decoration: const InputDecoration(labelText: "Link ảnh"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newFood = Food(
                id: food?.id ?? "",
                name: nameCtrl.text,
                price: double.tryParse(priceCtrl.text) ?? 0,
                description: descCtrl.text,
                imageUrl: imgCtrl.text,
              );
              if (food == null) {
                await _foodService.addFood(newFood);
              } else {
                await _foodService.updateFood(newFood);
              }
              if (mounted) Navigator.pop(context);
              _loadMenu();
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }

  // Xác nhận xóa
  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận"),
        content: const Text("Bạn có chắc chắn muốn xóa món này không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () {
              _deleteFood(id);
              Navigator.pop(context);
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
