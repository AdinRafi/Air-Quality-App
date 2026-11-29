
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';

class ResultPage extends StatelessWidget {
  final String city;

  const ResultPage({super.key, required this.city});

  static final token = dotenv.env['WAQI_TOKEN'];

  Future<Map<String, dynamic>> fetchAQI(String cityName) async {
    final url = Uri.https(
      'api.waqi.info',
      'feed/$cityName/',
      {
        'token' : token,
      },
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['status'] == 'ok') {
        return data['data'] as Map<String, dynamic>;
      } else {
        throw Exception('Kota tidak ditemukan atau API Limit.');
      }
    } else {
      throw Exception('Gagal terhubung ke server.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hasil AQI: $city'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchAQI(city),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Mengambil data...'),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          } else if (snapshot.hasData) {
            final aqiData = snapshot.data!;
            final aqiIndex = aqiData['aqi'];
            final stationName = aqiData['city']['name'];

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Indeks Kualitas Udara (AQI)',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$aqiIndex',
                      style: TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: _getAqiColor(aqiIndex),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Stasiun: $stationName',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(
            child: Text('Tidak ada data tersedia.'),
          );
        },
      ),
    );
  }

  Color _getAqiColor(dynamic aqi) {
    if (aqi is! int) return Colors.grey;
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.yellow[700]!;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;

    return Colors.brown;
  }
}
