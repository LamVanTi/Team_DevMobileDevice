import 'package:btl_mobile/data/models/user_model.dart';
import 'package:btl_mobile/data/services/user_service.dart';
import 'package:btl_mobile/features/landlord/profile/user_profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../data/services/room_service.dart';
import '../../../data/models/room_model.dart';
import '../room_detail/room_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RoomService _roomService = RoomService();

  String selectedCity = 'Hồ Chí Minh';
  String selectedType = 'Tất cả';

  final List<String> cities = ['Hồ Chí Minh', 'Hà Nội', 'Đà Nẵng'];
  final List<String> types = ['Tất cả', 'Phòng trọ', 'Căn hộ', 'Nhà nguyên căn'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'TÌM TRỌ',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline), // profile người dùng
            onPressed: () async {
              final firebaseUser = FirebaseAuth.instance.currentUser;
              if (firebaseUser == null) return;

              final result = await UserService()
                  .getUserWithCreatedAt(firebaseUser.uid);

              final appUser = result.$1;
              final createdAt = result.$2;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserProfileScreen(
                    firebaseUser: firebaseUser,
                    appUser: appUser,
                    createdAt: createdAt,
                    onLogout: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                  ),
                ),
              );
            },
          ),

        ],
      ),
      body: Column(
        children: [
          _buildFilter(),
          Expanded(child: _buildRoomList()),
        ],
      ),
    );
  }

  // ================= FILTER =================
  Widget _buildFilter() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // City
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.orange),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedCity,
                isExpanded: true,
                items: cities
                    .map(
                      (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedCity = value!);
                },
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Type
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: types.map((type) {
                final selected = selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: selected,
                    selectedColor: Colors.yellow,
                    onSelected: (_) {
                      setState(() => selectedType = type);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ================= ROOM LIST =================
  Widget _buildRoomList() {
    return StreamBuilder<List<Room>>(
      stream: _roomService.getRooms(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Chưa có phòng nào'));
        }

        final rooms = snapshot.data!
            .where(
              (room) =>
          (selectedType == 'Tất cả' ||
              room.type == selectedType) &&
              room.city == selectedCity,
        )
            .toList();

        if (rooms.isEmpty) {
          return const Center(child: Text('Không có phòng phù hợp'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: rooms.length,
          itemBuilder: (context, index) {
            return _roomCard(rooms[index]);
          },
        );
      },
    );
  }

  // ================= ROOM CARD =================
  Widget _roomCard(Room room) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoomDetailScreen(room: room),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Image.network(
                room.coverImage,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Giá: ${room.price}đ',
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 4),
                    Text('Diện tích: ${room.area}m²'),
                    const SizedBox(height: 4),
                    Text(
                      room.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // ================= DRAWER =================
  Drawer _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.orange),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.home, size: 40, color: Colors.white),
                SizedBox(height: 8),
                Text(
                  'TÌM TRỌ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ],
            ),
          ),
          _drawerItem(Icons.home, 'Trang chủ'),
          _drawerItem(Icons.search, 'Tìm phòng'),
          _drawerItem(Icons.favorite, 'Phòng yêu thích'),
          _drawerItem(Icons.person, 'Tài khoản'),
        ],
      ),
    );
  }

  ListTile _drawerItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {},
    );
  }
}
