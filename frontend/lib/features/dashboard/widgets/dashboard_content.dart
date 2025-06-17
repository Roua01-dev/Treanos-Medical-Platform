import 'dart:async';

import 'package:flutter/material.dart';
import 'package:frontend/core/models/user.dart';

class DashboardContent extends StatefulWidget {
  final User user;

  const DashboardContent({super.key, required this.user});
  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  late String _formattedDate;
  late String _formattedTime;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer =
        Timer.periodic(const Duration(minutes: 1), (Timer t) => _updateTime());
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _formattedDate = "${now.day}/${now.month}/${now.year}";
      _formattedTime =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 16,
            ),
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildStatsGrid(),
            const SizedBox(height: 24),
            _buildWaitingPatients(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: 2000,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔵 Boîte de date/heure en haut
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Today: $_formattedDate — $_formattedTime',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color.fromARGB(255, 2, 2, 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Good Day ${widget.user.firstname}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Deliver exceptional care. Quick access to patient records, appointments, and diagnostics, all in one secure environment.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monthly Patient, Visit Stats',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCardWithCircle(
                value: 70,
                total: 100,
                title: 'Patients',
                description:
                    'You\'ve provided care for 70 unique patients this month',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCardWithCircle(
                value: 60,
                total: 100,
                title: 'Appointments',
                description:
                    '60 consultations have been successfully completed',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCardWithCircle({
    required int value,
    required int total,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF5FB), // bleu très clair
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  value: value / total,
                  strokeWidth: 6,
                  backgroundColor: Colors.white,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Color(0xFF4A90E2)),
                ),
              ),
              Text(
                '$value',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String value, String label, String description, Color backgroundColor) {
    return Stack(
      children: [
        Container(
          height: 140,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4BA8E8),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 16,
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF4BA8E8),
              shape: BoxShape.circle,
            ),
            child: Icon(
              label == 'Patients' ? Icons.people : Icons.event,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingPatients() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Waiting Patients',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 260, // hauteur suffisante pour l'avatar + carte
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (context, index) => const SizedBox(width: 20),
            itemBuilder: (context, index) {
              return _buildPatientCard();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPatientCard() {
    return Stack(
      children: [
        // Carte blanche
        Padding(
          padding: const EdgeInsets.only(top: 20), // Espace pour l'avatar
          child: Container(
            width: 180,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(top: 5), // Ajuster selon besoin
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20), // Espace pour l'avatar
                Text(
                  'Cameron Williamson',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                SizedBox(height: 4),
                Text('20 Years Old', style: TextStyle(color: Colors.black54)),
                SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                          text: 'Disease: ',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: 'corona'),
                    ],
                  ),
                ),
                SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                          text: 'Status: ',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: 'Recovered'),
                    ],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Mar 20, 2025',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
        // Avatar circulaire positionné au-dessus
        Positioned(
          top: 0,
          left: 70, // Centré horizontalement (180/2 - 40/2 = 70)
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: Color.fromARGB(0, 49, 139, 223), // Couleur bleue du design
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Color(0xFF4BA8E8), size: 43),
          ),
        ),
      ],
    );
  }
}
