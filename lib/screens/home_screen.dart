import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _checkinDocId;
  String _studentName = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _studentName  = prefs.getString('student_name')   ?? 'Student';
      _checkinDocId = prefs.getString('checkin_doc_id'); // ✅ โหลด docId จาก storage
    });
  }

  // ✅ save docId ลง SharedPreferences
  Future<void> _saveCheckinDocId(String docId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('checkin_doc_id', docId);
    setState(() => _checkinDocId = docId);
  }

  // ✅ clear docId หลัง finish class เสร็จ
  Future<void> _clearCheckinDocId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('checkin_doc_id');
    setState(() => _checkinDocId = null);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = '${_weekday(now.weekday)} ${now.day}/${now.month}/${now.year + 543}';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFDBEAFE), Color(0xFFE0E7FF), Color(0xFFEDE9FE)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Header
                _glassCard(
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [Color(0xFF378ADD), Color(0xFF3C34B9)]),
                        ),
                        child: const Center(child: Icon(Icons.person, color: Colors.white)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('สวัสดี, $_studentName 👋',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0C447C))),
                          Text(dateStr, style: const TextStyle(fontSize: 12, color: Color(0xFF378ADD))),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Status Card
                _glassCard(
                  color: const Color(0xFF185FA5).withOpacity(0.1),
                  borderColor: const Color(0xFF185FA5).withOpacity(0.25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mobile App Development',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF0C447C))),
                      const SizedBox(height: 4),
                      const Text('ห้อง IT-301 · 09:00–12:00',
                          style: TextStyle(fontSize: 12, color: Color(0xFF378ADD))),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _checkinDocId != null
                              ? Colors.green.withOpacity(0.1)
                              : const Color(0xFF185FA5).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _checkinDocId != null
                                ? Colors.green.withOpacity(0.3)
                                : const Color(0xFF185FA5).withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _checkinDocId != null ? Icons.check_circle : Icons.location_on,
                              size: 14,
                              color: _checkinDocId != null ? Colors.green : const Color(0xFF185FA5),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _checkinDocId != null ? 'Check-in แล้ว ✓' : 'ยังไม่ได้ Check-in',
                              style: TextStyle(
                                fontSize: 11,
                                color: _checkinDocId != null ? Colors.green : const Color(0xFF0C447C),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Check-in Button
                _primaryButton(
                  label: _checkinDocId != null ? 'Check-in แล้ว ✓' : 'Check-in เข้าเรียน',
                  icon: Icons.login_rounded,
                  colors: _checkinDocId != null
                      ? [Colors.green.shade400, Colors.green.shade600]
                      : const [Color(0xFF185FA5), Color(0xFF3C34B9)],
                  onTap: _checkinDocId != null
                      ? null
                      : () async {
                          final docId = await Navigator.pushNamed(context, '/checkin');
                          if (docId != null && docId is String) {
                            await _saveCheckinDocId(docId); // ✅ save ลง storage
                          }
                        },
                ),
                const SizedBox(height: 12),

                // Finish Class Button
                _outlineButton(
                  label: 'Finish Class',
                  icon: Icons.logout_rounded,
                  onTap: _checkinDocId == null
                      ? null
                      : () async {
                          await Navigator.pushNamed(context, '/finish', arguments: _checkinDocId);
                          // ✅ หลัง finish กลับมา ให้ clear docId
                          await _clearCheckinDocId();
                        },
                ),

                if (_checkinDocId == null) ...[
                  const SizedBox(height: 8),
                  const Center(
                    child: Text('* กรุณา Check-in ก่อนจึงจะ Finish ได้',
                        style: TextStyle(fontSize: 11, color: Color(0xFF378ADD))),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child, Color? color, Color? borderColor}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color ?? Colors.white.withOpacity(0.6),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: borderColor ?? Colors.white.withOpacity(0.85)),
    ),
    child: child,
  );

  Widget _primaryButton({required String label, required IconData icon,
      required List<Color> colors, VoidCallback? onTap}) =>
    GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.6 : 1.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );

  Widget _outlineButton({required String label, required IconData icon, VoidCallback? onTap}) =>
    GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF185FA5).withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF185FA5), size: 20),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Color(0xFF185FA5), fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );

  String _weekday(int day) {
    const days = ['', 'จันทร์', 'อังคาร', 'พุธ', 'พฤหัส', 'ศุกร์', 'เสาร์', 'อาทิตย์'];
    return 'วัน${days[day]}ที่';
  }
}
