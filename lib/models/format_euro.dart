String formatEuro(double amount) =>
    '${amount.toStringAsFixed(2).replaceFirst('.', ',')} €';
