import 'package:flutter/material.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const SizedBox(height: 35),
              const Icon(
                Icons.account_balance_wallet_rounded,
                size: 95,
                color: Color(0xFF7257E8),
              ),
              const SizedBox(height: 15),
              const Text(
                'SAKUKU',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4324A5),
                  letterSpacing: 3,
                ),
              ),
              const Text(
                'Pengelola Uang Saku Mahasiswa',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF7257E8),
                ),
              ),
              const SizedBox(height: 35),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE6FF),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.savings_rounded,
                      size: 120,
                      color: Color(0xFF8058E8),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Kelola Keuanganmu dengan Mudah!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4324A5),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Catat pemasukan, pantau pengeluaran, '
                      'dan atur uang sakumu agar lebih terencana.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF77718B),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              _feature(
                Icons.bar_chart_rounded,
                'Pantau Pengeluaran',
              ),
              _feature(
                Icons.lightbulb_rounded,
                'Dapatkan Rekomendasi',
              ),
              _feature(
                Icons.track_changes_rounded,
                'Capai Tujuan Finansialmu',
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7257E8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Mulai  →',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF7257E8),
            size: 27,
          ),
          const SizedBox(width: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
