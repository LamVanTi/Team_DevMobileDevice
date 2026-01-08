import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/models/room_model.dart';
import '../../../data/services/room_service.dart';

class AddRoomScreen extends StatefulWidget {
  const AddRoomScreen({super.key});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  // ================= CONTROLLERS =================
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  // ================= SELECT =================
  String city = 'Hồ Chí Minh';
  String district = 'Thủ Đức';
  String type = 'Phòng trọ';

  final cities = ['Hồ Chí Minh', 'Hà Nội', 'Đà Nẵng'];
  final districts = ['Thủ Đức', 'Quận 1', 'Quận 7', 'Bình Thạnh'];
  final types = ['Phòng trọ', 'Căn hộ', 'Nhà nguyên căn'];

  // ================= IMAGES =================
  File? coverImage;
  List<File> detailImages = [];

  final ImagePicker _picker = ImagePicker();
  final RoomService _roomService = RoomService();

  bool _loading = false;

  // ================= PICK IMAGE =================
  Future<void> _pickCoverImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => coverImage = File(picked.path));
    }
  }

  Future<void> _pickDetailImages() async {
    if (detailImages.length >= 5) {
      _showError('Tối đa 5 ảnh chi tiết');
      return;
    }

    final picked = await _picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() {
        detailImages.addAll(
          picked.take(5 - detailImages.length).map((e) => File(e.path)),
        );
      });
    }
  }

  // ================= SUBMIT =================
  Future<void> _submit() async {
    if (_loading) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showError('Bạn chưa đăng nhập');
      return;
    }

    if (_titleCtrl.text.trim().isEmpty ||
        _priceCtrl.text.trim().isEmpty ||
        _areaCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty) {
      _showError('Vui lòng nhập đầy đủ thông tin bắt buộc');
      return;
    }

    final price = int.tryParse(_priceCtrl.text);
    final area = int.tryParse(_areaCtrl.text);

    if (price == null || area == null) {
      _showError('Giá và diện tích phải là số');
      return;
    }

    setState(() => _loading = true);

    try {
      final room = Room(
        id: '',
        title: _titleCtrl.text.trim(),
        price: price,
        area: area,
        address: _addressCtrl.text.trim(),
        city: city,
        district: district,
        type: type,
        description: _descriptionCtrl.text.trim(),
        coverImage: coverImage?.path ?? '',
        images: detailImages.map((e) => e.path).toList(),
        ownerId: user.uid,
        createdAt: Timestamp.now(),
      );

      await _roomService.addRoom(room);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng phòng thành công 🎉'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context); // ✅ quay lại Dashboard
    } catch (e) {
      debugPrint('ADD ROOM ERROR: $e');
      _showError('Có lỗi xảy ra khi đăng phòng');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng phòng')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input('Tiêu đề', _titleCtrl),
            _input('Giá (VNĐ)', _priceCtrl,
                keyboard: TextInputType.number),
            _input('Diện tích (m²)', _areaCtrl,
                keyboard: TextInputType.number),
            _input('Địa chỉ', _addressCtrl),
            _input('Mô tả', _descriptionCtrl, maxLines: 3),

            const SizedBox(height: 12),

            _dropdown('Thành phố', city, cities,
                    (v) => setState(() => city = v)),
            _dropdown('Khu vực', district, districts,
                    (v) => setState(() => district = v)),
            _dropdown('Loại phòng', type, types,
                    (v) => setState(() => type = v)),

            const SizedBox(height: 16),

            OutlinedButton(
              onPressed: _pickCoverImage,
              child: const Text('Chọn ảnh đại diện (không bắt buộc)'),
            ),

            OutlinedButton(
              onPressed: _pickDetailImages,
              child: const Text('Thêm ảnh chi tiết (tối đa 5)'),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('ĐĂNG PHÒNG'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= WIDGETS =================
  Widget _input(
      String label,
      TextEditingController ctrl, {
        TextInputType keyboard = TextInputType.text,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _dropdown(
      String label,
      String value,
      List<String> items,
      Function(String) onChanged,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items
            .map(
              (e) => DropdownMenuItem(
            value: e,
            child: Text(e),
          ),
        )
            .toList(),
        onChanged: (v) => onChanged(v!),
      ),
    );
  }
}
