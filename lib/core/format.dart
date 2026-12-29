/// 1250000 -> "1 250 000 Ar"
String ar(int montant) {
  final chiffres = montant.abs().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'), (_) => ' ');
  return '${montant < 0 ? '-' : ''}$chiffres Ar';
}
