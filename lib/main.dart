import 'package:flutter/material.dart';
import 'package:adivery/adivery.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تبلیغات ادیوری',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: InterstitialAdPage(),
      ),
    );
  }
}

class InterstitialAdPage extends StatefulWidget {
  const InterstitialAdPage({super.key});

  @override
  State<InterstitialAdPage> createState() => _InterstitialAdPageState();
}

class _InterstitialAdPageState extends State<InterstitialAdPage> {
  static const String appId = '6b734857-7645-40fa-a202-6c01e852d5e5';
  static const String placementId = '8e7519a5-1e39-4f2c-b9c8-8dba719c82d6';

  String _statusText = 'در حال آماده‌سازی تبلیغ...';
  bool _isAdReady = false;

  @override
  void initState() {
    super.initState();
    _initAdivery();
  }

  void _initAdivery() {
    AdiveryPlugin.initialize(appId);

    AdiveryPlugin.addListener(
      onInterstitialLoaded: (placement) {
        if (!mounted) return;
        setState(() {
          _isAdReady = true;
          _statusText = 'تبلیغ آماده نمایش است';
        });
      },
      onInterstitialShown: (placement) {
        if (!mounted) return;
        setState(() {
          _isAdReady = false;
          _statusText = 'تبلیغ نمایش داده شد';
        });
      },
      onInterstitialClosed: (placement) {
        if (!mounted) return;
        setState(() {
          _isAdReady = false;
          _statusText = 'در حال بارگذاری تبلیغ بعدی...';
        });
        AdiveryPlugin.prepareInterstitialAd(placementId);
      },
      onError: (placement, error) {
        if (!mounted) return;
        setState(() {
          _isAdReady = false;
          _statusText = 'خطا در بارگذاری تبلیغ: $error';
        });
      },
    );

    AdiveryPlugin.prepareInterstitialAd(placementId);
  }

  Future<void> _showInterstitialAd() async {
    final bool? isLoaded = await AdiveryPlugin.isLoaded(placementId);
    if (isLoaded == true) {
      AdiveryPlugin.show(placementId);
    } else {
      if (!mounted) return;
      setState(() {
        _statusText = 'تبلیغ هنوز آماده نیست، در حال تلاش مجدد...';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تبلیغ هنوز بارگذاری نشده است، چند لحظه صبر کنید...'),
          duration: Duration(seconds: 2),
        ),
      );
      AdiveryPlugin.prepareInterstitialAd(placementId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نمایش تبلیغ میان‌صفحه‌ای'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 200,
                height: 56,
                child: ElevatedButton(
                  onPressed: _showInterstitialAd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('نمایش'),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _statusText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: _isAdReady ? Colors.green.shade700 : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
