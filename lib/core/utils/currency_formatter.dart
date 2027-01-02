import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Utilitário de conversão e formatação monetária para BRL.
///
/// Toda a camada de persistência e regras de negócio trafega valores inteiros
/// em centavos (`int`). A conversão para reais ocorre exclusivamente na
/// formatação textual para a interface.
abstract final class CurrencyFormatter {
  static final NumberFormat _brlFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );
  static final RegExp _nonDigits = RegExp(r'[^0-9]');

  /// Formata um valor inteiro em centavos para `R$ 1.234,56`.
  static String formatCents(
    int cents, {
    bool signed = false,
  }) {
    final isNegative = cents < 0;
    final absCents = cents.abs();
    final formattedAbs = _brlFormat.format(absCents / 100.0);

    if (isNegative) {
      return '-$formattedAbs';
    }
    if (signed && cents > 0) {
      return '+$formattedAbs';
    }
    return formattedAbs;
  }

  /// Extrai os dígitos de uma string digitada e retorna o total exato em centavos.
  ///
  /// Exemplo: `"R$ 1.250,90"` -> `125090`.
  static int parseDigitsToCents(String input) {
    final digitsOnly = input.replaceAll(_nonDigits, '');
    if (digitsOnly.isEmpty) {
      return 0;
    }
    return int.parse(digitsOnly);
  }
}

/// Formatter de campo de texto que mantém a digitação alinhada em centavos de BRL
/// sem passar por `double.parse`.
class BrlCentInputFormatter extends TextInputFormatter {
  const BrlCentInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(CurrencyFormatter._nonDigits, '');
    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }

    final cents = digits.isEmpty ? 0 : int.parse(digits);
    final formatted = CurrencyFormatter.formatCents(cents);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
