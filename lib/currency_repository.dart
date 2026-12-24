import 'api_client.dart';

class RatesModel {
  final String base;
  final Map<String, double> rates;
  final DateTime updated;

  RatesModel({required this.base, required this.rates, required this.updated});
}

class CurrencyRepository {
  final ApiClient _client;
  CurrencyRepository([ApiClient? client]) : _client = client ?? ApiClient();

  Future<RatesModel> fetchRates(String base) async {
    final data = await _client.getRates(base);
    final ratesRaw = data['rates'] as Map<String, dynamic>;
    final rates = ratesRaw.map((k, v) => MapEntry(k, (v as num).toDouble()));
    final updatedStr = data['time_last_update_utc'] as String?;
    final updated = updatedStr != null
        ? DateTime.tryParse(updatedStr) ?? DateTime.now()
        : DateTime.now();

    return RatesModel(base: base, rates: rates, updated: updated);
  }
}