import 'package:flutter/foundation.dart';
import 'currency_repository.dart';

enum ConvertStatus { idle, loading, success, error }

class ConverterState extends ChangeNotifier {
  final CurrencyRepository _repo;
  ConverterState([CurrencyRepository? repo]) : _repo = repo ?? CurrencyRepository();

  ConvertStatus _status = ConvertStatus.idle;
  String? _error;
  RatesModel? _rates;
  double? _amount;
  String _from = 'EUR';
  String _to = 'RUB';
  double? _result;

  ConvertStatus get status => _status;
  String? get error => _error;
  RatesModel? get rates => _rates;
  String get from => _from;
  String get to => _to;
  double? get result => _result;

  void setFrom(String c) { _from = c; _rates = null; _result = null; notifyListeners(); }
  void setTo(String c) { _to = c; _result = null; notifyListeners(); }

  void swap() {
    final t = _from;
    _from = _to;
    _to = t;
    _rates = null;
    _result = null;
    notifyListeners();
  }

  Future<void> convert(String amountText) async {
    final trimmed = amountText.trim().replaceAll(',', '.');
    if (trimmed.isEmpty) {
      _status = ConvertStatus.error;
      _error = 'Введите сумму';
      notifyListeners();
      return;
    }
    final amount = double.tryParse(trimmed);
    if (amount == null || amount < 0) {
      _status = ConvertStatus.error;
      _error = 'Некорректная сумма';
      notifyListeners();
      return;
    }
    _amount = amount;
    _status = ConvertStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final rates = await _repo.fetchRates(_from);
      _rates = rates;
      final rate = rates.rates[_to];
      if (rate == null) {
        _status = ConvertStatus.error;
        _error = 'Валюта $_to не поддерживается';
        notifyListeners();
        return;
      }
      _result = amount * rate;
      _status = ConvertStatus.success;
    } catch (e) {
      _status = ConvertStatus.error;
      _error = 'Ошибка сети: $e';
    }
    notifyListeners();
  }

  double get currentRate {
    if (_rates == null) return 0;
    return _rates!.rates[_to] ?? 0;
  }
}