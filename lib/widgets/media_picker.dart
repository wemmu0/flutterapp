import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// 📸 Widget สำหรับเลือกไฟล์รูปภาพจากแกลเลอรี
class MediaPicker extends StatefulWidget {
  // ฟังก์ชัน callback เมื่อเลือกรูปภาพเสร็จแล้ว จะส่งไฟล์กลับไปให้ผู้เรียกใช้งาน
  final Function(File) onPicked;

  const MediaPicker({super.key, required this.onPicked});

  @override
  State<MediaPicker> createState() => _MediaPickerState();
}

class _MediaPickerState extends State<MediaPicker> {
  // ตัวแปรเก็บไฟล์ภาพที่ผู้ใช้เลือกไว้
  File? _picked;

  // 📥 ฟังก์ชันสำหรับเปิดแกลเลอรีเพื่อเลือกรูปภาพ
  Future<void> pickImage() async {
    final picker = ImagePicker(); // ตัวช่วยในการเลือกไฟล์ (จาก package image_picker)
    final picked = await picker.pickImage(source: ImageSource.gallery); // เปิดแกลเลอรีให้ผู้ใช้เลือกภาพ

    // ถ้าเลือกภาพแล้ว (ไม่กดยกเลิก)
    if (picked != null) {
      File file = File(picked.path); // แปลง path ที่ได้เป็นอ็อบเจ็กต์ File
      setState(() {
        _picked = file; // อัปเดตรูปภาพที่เลือก เพื่อแสดงผลบนหน้าจอ
      });
      widget.onPicked(file); // เรียก callback ส่งไฟล์กลับไปยังหน้าที่เรียกใช้ MediaPicker
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🧱 สร้าง UI แสดงปุ่มเลือกภาพและตัวอย่างรูปที่เลือกไว้
    return Column(
      children: [
        // ถ้ามีรูปแล้วให้แสดงภาพบนจอ ไม่งั้นแสดงกล่องเปล่า
        _picked != null ? Image.file(_picked!) : const SizedBox(),

        // ปุ่มกดเพื่อเปิดแกลเลอรีเลือกภาพ
        ElevatedButton(
          onPressed: pickImage,
          child: const Text('Pick Image'),
        ),
      ],
    );
  }
}
