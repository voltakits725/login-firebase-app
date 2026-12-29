library;

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _dua(int n) => n.toString().padLeft(2, '0');

bool _hariSama(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatJam(DateTime t) => '${_dua(t.hour)}:${_dua(t.minute)}';

String formatWaktuDaftar(DateTime t, {DateTime? now}) {
  now ??= DateTime.now();
  if (_hariSama(t, now)) return formatJam(t);
  if (_hariSama(t, now.subtract(const Duration(days: 1)))) return 'Kemarin';
  return '${_dua(t.day)}/${_dua(t.month)}/${_dua(t.year % 100)}';
}

String formatLabelTanggal(DateTime t, {DateTime? now}) {
  now ??= DateTime.now();
  if (_hariSama(t, now)) return 'Hari ini';
  if (_hariSama(t, now.subtract(const Duration(days: 1)))) return 'Kemarin';
  return '${t.day} ${_bulan[t.month - 1]} ${t.year}';
}

bool hariSama(DateTime a, DateTime b) => _hariSama(a, b);

String? formatStatusOnline({
  required bool isOnline,
  DateTime? lastSeenAt,
  DateTime? now,
}) {
  if (isOnline) return 'Online';
  if (lastSeenAt == null) return null;
  now ??= DateTime.now();
  if (_hariSama(lastSeenAt, now)) {
    return 'terakhir dilihat hari ini ${formatJam(lastSeenAt)}';
  }
  if (_hariSama(lastSeenAt, now.subtract(const Duration(days: 1)))) {
    return 'terakhir dilihat kemarin ${formatJam(lastSeenAt)}';
  }
  return 'terakhir dilihat ${formatWaktuDaftar(lastSeenAt, now: now)}';
}