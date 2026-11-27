import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

/// Public REST API (tanpa API key): https://dummyjson.com/docs/quotes
class QuoteService {
  static const _base = 'https://dummyjson.com/quotes';
  static const _timeout = Duration(seconds: 10);

  Future<Quote> random() async {
    final res = await http.get(Uri.parse('$_base/random')).timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Server error (${res.statusCode})');
    }
    return Quote.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<Quote>> list({int limit = 20, int skip = 0}) async {
    final res = await http
        .get(Uri.parse('$_base?limit=$limit&skip=$skip'))
        .timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Server error (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return (body['quotes'] as List)
        .map((e) => Quote.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
