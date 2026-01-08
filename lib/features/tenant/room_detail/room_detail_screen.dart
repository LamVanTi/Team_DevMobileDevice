import 'package:flutter/material.dart';
import '../../../data/models/room_model.dart';

class RoomDetailScreen extends StatelessWidget {
  final Room room;

  const RoomDetailScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final images = [room.coverImage, ...room.images];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết phòng'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 250,
              child: PageView.builder(
                itemCount: images.length,
                itemBuilder: (_, index) {
                  return Image.network(
                    images[index],
                    fit: BoxFit.cover,
                    width: double.infinity,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    'Giá: ${room.price}đ / tháng',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text('Diện tích: ${room.area} m²'),
                  const SizedBox(height: 8),

                  Text('Địa chỉ: ${room.address}'),
                  const SizedBox(height: 8),

                  Text('Khu vực: ${room.district}, ${room.city}'),

                  const Divider(height: 32),

                  const Text(
                    'Mô tả',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    room.description.isEmpty
                        ? 'Chưa có mô tả'
                        : room.description,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
