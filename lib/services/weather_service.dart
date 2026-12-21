import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  /// Open-Meteo free API, Dhaka coordinates. No key needed.
  Future<String> dhakaWeather() async {
    try {
      final uri = Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=23.8103&longitude=90.4125'
          '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m'
          '&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max'
          '&timezone=Asia%2FDhaka&forecast_days=1');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return 'দুঃখিত, আবহাওয়ার তথ্য এখন পাওয়া যাচ্ছে না।';
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      final cur = j['current'] as Map<String, dynamic>;
      final daily = j['daily'] as Map<String, dynamic>;
      final temp = (cur['temperature_2m'] as num).toStringAsFixed(0);
      final hum = cur['relative_humidity_2m'];
      final wind = (cur['wind_speed_10m'] as num).toStringAsFixed(0);
      final maxT = (daily['temperature_2m_max'][0] as num).toStringAsFixed(0);
      final minT = (daily['temperature_2m_min'][0] as num).toStringAsFixed(0);
      final rain = daily['precipitation_probability_max'][0];
      return 'ঢাকায় এখন $temp°C, আর্দ্রতা $hum%, বাতাস $wind km/h. '
          'আজ সর্বোচ্চ $maxT°C, সর্বনিম্ন $minT°C, বৃষ্টির সম্ভাবনা $rain%.';
    } catch (_) {
      return 'দুঃখিত, ইন্টারনেট সংযোগ ছাড়া আবহাওয়া জানাতে পারছি না।';
    }
  }
}
