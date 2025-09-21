import 'dart:convert';
import 'package:http/http.dart' as http;
//const String apiKey='c94e79d8-0e19-47d3-ac90-777de3cc0b45';
//const String baseUrl='https://rest.coinapi.io/v1/exchangerate/';

const List<String> currenciesList = [
  'AUD',
  'BRL',
  'CAD',
  'CNY',
  'EUR',
  'GBP',
  'HKD',
  'IDR',
  'ILS',
  'INR',
  'JPY',
  'MXN',
  'NOK',
  'NZD',
  'PLN',
  'RON',
  'RUB',
  'SEK',
  'SGD',
  'USD',
  'ZAR'
];

const List<String> cryptoList = [
  'BTC',
  'ETH',
  'LTC',
];

class CoinData {
Future <double?>getCoinData( String currency) async {
  final url = Uri.parse('https://api.coinbase.com/v2/prices/BTC-$currency/spot');
  final res = await http.get(url);
  if (res.statusCode == 200) {
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final amountStr = data['data']['amount'] as String; // e.g. "67890.12"
    return double.tryParse(amountStr);
  } else {
    print('Error ${res.statusCode}: ${res.body}');
    return null;
  }
}
Future<Map<String, double?>> getAllRates(String currency) async {
  final results = await Future.wait(
    cryptoList.map((c) => getCoinData( currency)),
  );
  final map = <String, double?>{};
  for (var i = 0; i < cryptoList.length; i++) {
    map[cryptoList[i]] = results[i];
  }
  return map;
}

}
