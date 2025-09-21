import 'dart:io' show Platform;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'coin_data.dart';

class PriceScreen extends StatefulWidget {
  @override
  _PriceScreenState createState() => _PriceScreenState();
}

class _PriceScreenState extends State<PriceScreen> {
  final _api = CoinData();

  String selectedCurrency = 'USD';
  Map<String, double?> rates = {}; // { 'BTC': ..., 'ETH': ..., 'LTC': ... }
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchAll();
  }

  Future<void> _fetchAll() async {
    setState(() => isLoading = true);
    final data = await _api.getAllRates(selectedCurrency);
    if (!mounted) return;
    setState(() {
      rates = data;
      isLoading = false;
    });
  }

  DropdownButton<String> _androidPicker() {
    return DropdownButton<String>(
      value: selectedCurrency,
      items: [
        for (final c in currenciesList)
          DropdownMenuItem(value: c, child: Text(c)),
      ],
      onChanged: (value) {
        if (value == null) return;
        setState(() => selectedCurrency = value);
        _fetchAll();
      },
    );
  }

  CupertinoPicker _iosPicker() {
    return CupertinoPicker(
      itemExtent: 36,
      magnification: 1.1,
      squeeze: 1.2,
      useMagnifier: true,
      onSelectedItemChanged: (index) {
        final value = currenciesList[index];
        setState(() => selectedCurrency = value);
        _fetchAll();
      },
      children: currenciesList
          .map((c) => Center(child: Text(c, style: const TextStyle(fontSize: 18))))
          .toList(),
    );
  }

  Widget _platformPicker() => Platform.isIOS ? _iosPicker() : _androidPicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🤑 Coin Ticker')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // List of crypto price cards
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Column(
              children: [
                for (final symbol in cryptoList)
                  PriceCard(
                    crypto: symbol,
                    currency: selectedCurrency,
                    rateText: isLoading
                        ? 'Loading…'
                        : (rates[symbol] != null
                        ? rates[symbol]!.toStringAsFixed(2)
                        : '—'),
                  ),
              ],
            ),
          ),
          // Picker
          Container(
            height: 150,
            alignment: Alignment.center,
            padding: const EdgeInsets.only(bottom: 30),
            color: Colors.lightBlue,
            child: _platformPicker(),
          ),
        ],
      ),
    );
  }
}

class PriceCard extends StatelessWidget {
  const PriceCard({
    Key? key,
    required this.crypto,
    required this.currency,
    required this.rateText,
  }) : super(key: key);

  final String crypto;
  final String currency;
  final String rateText;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.lightBlueAccent,
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 28),
        child: Text(
          '1 $crypto = $rateText $currency',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, color: Colors.white),
        ),
      ),
    );
  }
}
