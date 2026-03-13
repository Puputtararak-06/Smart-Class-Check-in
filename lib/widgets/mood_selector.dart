import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  final int selectedMood;
  final Function(int) onMoodSelected;

  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onMoodSelected,
  });

  // รายการ emoji + label
  static const List<Map<String, dynamic>> moods = [
    {'score': 1, 'emoji': '😡', 'label': 'แย่มาก'},
    {'score': 2, 'emoji': '🙁', 'label': 'แย่'},
    {'score': 3, 'emoji': '😐', 'label': 'เฉยๆ'},
    {'score': 4, 'emoji': '🙂', 'label': 'ดี'},
    {'score': 5, 'emoji': '😄', 'label': 'ดีมาก'},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: moods.map((mood) {
        final bool isSelected = selectedMood == mood['score'];
        return GestureDetector(
          onTap: () => onMoodSelected(mood['score']),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              // ถ้าเลือกอยู่ → พื้นหลังฟ้าอ่อน + border ฟ้า
              color: isSelected
                  ? const Color(0xFF185FA5).withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF185FA5)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  mood['emoji'],
                  style: TextStyle(
                    // ถ้าเลือก → emoji ใหญ่ขึ้น
                    fontSize: isSelected ? 32 : 26,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mood['label'],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isSelected
                        ? const Color(0xFF185FA5)
                        : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}