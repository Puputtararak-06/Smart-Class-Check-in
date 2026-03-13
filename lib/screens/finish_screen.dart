import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/firestore_service.dart';

// ✅ QR ที่ถูกต้องสำหรับ Finish
const _validFinishQR = 'CLASS-IT301-FINISH-2025';

class FinishScreen extends StatefulWidget {
  const FinishScreen({super.key});

  @override
  State<FinishScreen> createState() => _FinishScreenState();
}

class _FinishScreenState extends State<FinishScreen> {
  final _service = FirestoreService();

  String _qrValue = '';
  bool _isLoading = false;
  bool _qrScanned = false;
  bool _qrValid   = false;

  double _lat = 0, _lng = 0;
  bool _gpsReady = false;

  final _learnedCtrl  = TextEditingController();
  final _feedbackCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getGPS();
  }

  @override
  void dispose() {
    _learnedCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  Future<void> _getGPS() async {
    try {
      final pos = await _service.getLocation();
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _gpsReady = true;
      });
    } catch (e) {
      if (mounted) _showSnack('ไม่สามารถดึง GPS ได้: $e');
    }
  }

  // ✅ BottomSheet — ไม่ push route ใหม่
  Future<void> _scanQR() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QRBottomSheet(
        onScanned: (value) {
          final isValid = value == _validFinishQR;
          setState(() {
            _qrValue   = value;
            _qrScanned = true;
            _qrValid   = isValid;
          });
          Navigator.pop(context); // ปิด bottom sheet เท่านั้น
          if (!isValid) _showSnack('❌ QR Code ไม่ถูกต้อง กรุณาสแกน QR Finish');
        },
        onSkip: () {
          setState(() {
            _qrValue   = _validFinishQR;
            _qrScanned = true;
            _qrValid   = true;
          });
          Navigator.pop(context); // ปิด bottom sheet เท่านั้น
        },
      ),
    );
  }

  Future<void> _submit() async {
    if (!_gpsReady)  { _showSnack('รอ GPS สักครู่...'); return; }
    if (!_qrScanned) { _showSnack('กรุณาสแกน QR Code ก่อน'); return; }
    if (!_qrValid)   { _showSnack('❌ QR Code ไม่ถูกต้อง'); return; }
    if (_learnedCtrl.text.isEmpty || _feedbackCtrl.text.isEmpty) {
      _showSnack('กรุณากรอกข้อมูลให้ครบ'); return;
    }

    setState(() => _isLoading = true);
    try {
      final docId = ModalRoute.of(context)?.settings.arguments as String?;
      if (docId == null) {
        _showSnack('ไม่พบข้อมูล Check-in กรุณาเช็คอินก่อน');
        setState(() => _isLoading = false);
        return;
      }

      await _service.updateFinish(
        docId: docId,
        finishLat: _lat,
        finishLng: _lng,
        learnedToday: _learnedCtrl.text.trim(),
        feedback: _feedbackCtrl.text.trim(),
      );

      if (!mounted) return;
      _showSnack('🎉 จบคาบเรียนเรียบร้อย!');
      await Future.delayed(const Duration(seconds: 1));
      Navigator.popUntil(context, (route) => route.isFirst);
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

                // AppBar
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios, color: Color(0xFF3C34B9)),
                    ),
                    const SizedBox(width: 8),
                    const Text('Finish Class',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF0C447C))),
                  ],
                ),
                const SizedBox(height: 20),

                // GPS
                _glassCard(
                  borderColor: const Color(0xFF3C34B9).withOpacity(0.25),
                  child: Row(
                    children: [
                      Icon(
                        _gpsReady ? Icons.location_on : Icons.location_searching,
                        color: const Color(0xFF3C34B9), size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _gpsReady
                              ? 'GPS: ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)} ✓'
                              : 'กำลังดึง GPS...',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF26215C)),
                        ),
                      ),
                      if (!_gpsReady)
                        const SizedBox(width: 16, height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF3C34B9))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // QR
                _sectionLabel('สแกน QR Code อีกครั้ง'),
                _glassCard(
                  child: GestureDetector(
                    onTap: _scanQR,
                    child: Column(
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3C34B9).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: !_qrScanned ? const Color(0xFF3C34B9)
                                  : _qrValid ? Colors.green : Colors.red,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            !_qrScanned ? Icons.qr_code_scanner
                                : _qrValid ? Icons.check_circle : Icons.cancel,
                            size: 40,
                            color: !_qrScanned ? const Color(0xFF3C34B9)
                                : _qrValid ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          !_qrScanned ? 'แตะเพื่อสแกน QR Code'
                              : _qrValid ? 'QR ถูกต้อง ✓'
                              : '❌ QR ไม่ถูกต้อง แตะเพื่อสแกนใหม่',
                          style: TextStyle(
                            fontSize: 12,
                            color: !_qrScanned ? const Color(0xFF3C34B9)
                                : _qrValid ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Post-class Form
                _sectionLabel('Post-class Reflection'),
                _glassCard(
                  child: Column(
                    children: [
                      _inputField(controller: _learnedCtrl, hint: 'วันนี้ได้เรียนรู้อะไรบ้าง?',
                          icon: Icons.school_outlined, maxLines: 3),
                      const SizedBox(height: 10),
                      _inputField(controller: _feedbackCtrl, hint: 'Feedback ต่อวิชา/อาจารย์',
                          icon: Icons.rate_review_outlined, maxLines: 3),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Submit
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
                          : const Text('จบคาบเรียน 🎉',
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

  Widget _glassCard({required Widget child, Color? borderColor}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.6),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: borderColor ?? Colors.white.withOpacity(0.85)),
    ),
    child: child,
  );

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(
        fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF3C34B9), letterSpacing: 0.5)),
  );

  Widget _inputField({required TextEditingController controller, required String hint,
      required IconData icon, int maxLines = 1}) =>
    TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 13, color: Color(0xFF0C447C)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF85B7EB)),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF3C34B9)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.75),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFF3C34B9).withOpacity(0.2))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFF3C34B9).withOpacity(0.2))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF3C34B9))),
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      ),
    );
}

// ── QR Bottom Sheet ───────────────────────────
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
                const Text('สแกน QR Finish Class',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0C447C))),
                TextButton(
                  onPressed: onSkip,
                  child: const Text('ข้าม (Test)', style: TextStyle(color: Color(0xFF3C34B9))),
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
