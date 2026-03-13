import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/checkin_model.dart';
import '../services/firestore_service.dart';
import '../widgets/mood_selector.dart';

// ✅ QR ที่ถูกต้องสำหรับ Check-in
const _validCheckinQR = 'CLASS-IT301-CHECKIN-2025';

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  final _service = FirestoreService();

  String _qrValue = '';
  int _mood = 3;
  bool _isLoading = false;
  bool _qrScanned = false;
  bool _qrValid = false;

  final _prevTopicCtrl     = TextEditingController();
  final _expectedTopicCtrl = TextEditingController();

  double _lat = 0, _lng = 0;
  bool _gpsReady = false;

  @override
  void initState() {
    super.initState();
    _getGPS();
  }

  @override
  void dispose() {
    _prevTopicCtrl.dispose();
    _expectedTopicCtrl.dispose();
    super.dispose();
  }

  Future<void> _getGPS() async {
    setState(() => _isLoading = true);
    try {
      final pos = await _service.getLocation();
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _gpsReady = true;
      });
    } catch (e) {
      _showSnack('ไม่สามารถดึง GPS ได้: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _scanQR() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QRBottomSheet(
        onScanned: (value) {
          final isValid = value == _validCheckinQR;
          setState(() {
            _qrValue   = value;
            _qrScanned = true;
            _qrValid   = isValid;
          });
          Navigator.pop(context);
          if (!isValid) _showSnack('❌ QR Code ไม่ถูกต้อง กรุณาสแกน QR Check-in');
        },
        onSkip: () {
          setState(() {
            _qrValue   = _validCheckinQR;
            _qrScanned = true;
            _qrValid   = true;
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _submit() async {
    if (!_gpsReady)  { _showSnack('รอ GPS สักครู่...'); return; }
    if (!_qrScanned) { _showSnack('กรุณาสแกน QR Code ก่อน'); return; }
    if (!_qrValid)   { _showSnack('❌ QR Code ไม่ถูกต้อง'); return; }
    if (_prevTopicCtrl.text.isEmpty || _expectedTopicCtrl.text.isEmpty) {
      _showSnack('กรุณากรอกข้อมูลให้ครบ'); return;
    }

    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentId   = prefs.getString('student_id')   ?? '';
      final studentName = prefs.getString('student_name') ?? '';

      if (studentId.isEmpty) {
        _showSnack('ไม่พบข้อมูลนักศึกษา');
        setState(() => _isLoading = false);
        return;
      }

      final model = CheckinModel(
        id: const Uuid().v4(),
        studentId: '$studentId - $studentName',
        lat: _lat,
        lng: _lng,
        checkinTime: DateTime.now(),
        qrValue: _qrValue,
        prevTopic: _prevTopicCtrl.text.trim(),
        expectedTopic: _expectedTopicCtrl.text.trim(),
        moodBefore: _mood,
      );

      await _service.saveCheckin(model);

      if (!mounted) return;
      Navigator.pop(context, model.id);
    } catch (e) {
      if (mounted) _showSnack('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios, color: Color(0xFF185FA5)),
                    ),
                    const SizedBox(width: 8),
                    const Text('Check-in เข้าเรียน',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF0C447C))),
                  ],
                ),
                const SizedBox(height: 20),

                // GPS
                _glassCard(
                  child: Row(
                    children: [
                      Icon(_gpsReady ? Icons.location_on : Icons.location_off,
                          color: const Color(0xFF185FA5), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _gpsReady
                              ? 'GPS: ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)} ✓'
                              : 'ยังไม่ได้รับตำแหน่ง',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF0C447C)),
                        ),
                      ),
                      GestureDetector(
                        onTap: _isLoading ? null : _getGPS,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFF185FA5), borderRadius: BorderRadius.circular(8)),
                          child: _isLoading
                              ? const SizedBox(width: 14, height: 14,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('รับตำแหน่ง', style: TextStyle(color: Colors.white, fontSize: 11)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // QR
                _sectionLabel('สแกน QR Code'),
                _glassCard(
                  child: GestureDetector(
                    onTap: _scanQR,
                    child: Column(
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF185FA5).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: !_qrScanned ? const Color(0xFF185FA5) : _qrValid ? Colors.green : Colors.red,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            !_qrScanned ? Icons.qr_code_scanner : _qrValid ? Icons.check_circle : Icons.cancel,
                            size: 40,
                            color: !_qrScanned ? const Color(0xFF185FA5) : _qrValid ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          !_qrScanned ? 'แตะเพื่อสแกน QR Code'
                              : _qrValid ? 'QR ถูกต้อง ✓'
                              : '❌ QR ไม่ถูกต้อง แตะเพื่อสแกนใหม่',
                          style: TextStyle(
                            fontSize: 12,
                            color: !_qrScanned ? const Color(0xFF185FA5) : _qrValid ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Form
                _sectionLabel('Pre-class Reflection'),
                _glassCard(
                  child: Column(
                    children: [
                      _inputField(controller: _prevTopicCtrl, hint: 'ครั้งที่แล้วเรียนเรื่องอะไร?', icon: Icons.history),
                      const SizedBox(height: 10),
                      _inputField(controller: _expectedTopicCtrl, hint: 'วันนี้คาดว่าจะเรียนเรื่องอะไร?', icon: Icons.lightbulb_outline),
                      const SizedBox(height: 16),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('อารมณ์ก่อนเรียน',
                            style: TextStyle(fontSize: 13, color: Color(0xFF378ADD), fontWeight: FontWeight.w500)),
                      ),
                      const SizedBox(height: 8),
                      MoodSelector(selectedMood: _mood, onMoodSelected: (val) => setState(() => _mood = val)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                GestureDetector(
                  onTap: _isLoading ? null : _submit,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF185FA5), Color(0xFF3C34B9)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('ยืนยัน Check-in ✓',
                              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.6),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.85)),
    ),
    child: child,
  );

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(
        fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF185FA5), letterSpacing: 0.5)),
  );

  Widget _inputField({required TextEditingController controller, required String hint, required IconData icon}) =>
    TextField(
      controller: controller,
      style: const TextStyle(fontSize: 13, color: Color(0xFF0C447C)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF85B7EB)),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF378ADD)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.75),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFF185FA5).withOpacity(0.2))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFF185FA5).withOpacity(0.2))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF185FA5))),
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      ),
    );
}

class _QRBottomSheet extends StatelessWidget {
  final void Function(String) onScanned;
  final VoidCallback onSkip;
  const _QRBottomSheet({required this.onScanned, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('สแกน QR Check-in',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0C447C))),
                TextButton(
                  onPressed: onSkip,
                  child: const Text('ข้าม (Test)', style: TextStyle(color: Color(0xFF185FA5))),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              child: MobileScanner(
                onDetect: (capture) {
                  if (capture.barcodes.isEmpty) return;
                  final value = capture.barcodes.first.rawValue;
                  if (value != null) onScanned(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
