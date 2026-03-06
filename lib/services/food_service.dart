import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_model.dart';

class FoodService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Sử dụng một tham chiếu Collection chung để code gọn sạch hơn
  final CollectionReference _menuCollection = FirebaseFirestore.instance
      .collection('menu');

  // HÀM LẤY DANH SÁCH (Đã gộp và tối ưu)
  Future<List<Food>> fetchMenu() async {
    try {
      // 1. Giả lập độ trễ 2 giây để thấy trạng thái Loading
      await Future.delayed(const Duration(seconds: 2));

      // 2. Lấy dữ liệu trực tiếp từ Server (bỏ qua Cache)
      // Việc này giúp hiển thị giao diện Lỗi ngay lập tức khi bạn tắt mạng
      QuerySnapshot snapshot = await _menuCollection.get(
        const GetOptions(source: Source.server),
      );

      return snapshot.docs.map((doc) {
        return Food.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      // Quăng lỗi ra ngoài để UI bắt được và hiển thị giao diện Lỗi (Error UI)
      throw Exception(
        "Không thể tải thực đơn. Vui lòng kiểm tra kết nối mạng!",
      );
    }
  }

  // THÊM MÓN ĂN MỚI
  Future<void> addFood(Food food) async {
    try {
      await _menuCollection.add({
        'name': food.name,
        'description': food.description,
        'price': food.price,
        'imageUrl': food.imageUrl,
      });
    } catch (e) {
      throw Exception("Lỗi khi thêm món ăn: $e");
    }
  }

  // CẬP NHẬT MÓN ĂN
  Future<void> updateFood(Food food) async {
    try {
      await _menuCollection.doc(food.id).update({
        'name': food.name,
        'description': food.description,
        'price': food.price,
        'imageUrl': food.imageUrl,
      });
    } catch (e) {
      throw Exception("Lỗi khi cập nhật: $e");
    }
  }

  // XÓA MÓN ĂN
  Future<void> deleteFood(String id) async {
    try {
      await _menuCollection.doc(id).delete();
    } catch (e) {
      throw Exception("Lỗi khi xóa món: $e");
    }
  }
}
