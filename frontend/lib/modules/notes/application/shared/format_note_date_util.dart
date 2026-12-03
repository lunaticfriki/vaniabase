const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "14:05" for today, "3 Dec" for this year, "3 Dec 2025" otherwise.
String formatNoteDateUtil(DateTime date, {DateTime? now}) {
  final local = date.toLocal();
  final reference = (now ?? DateTime.now()).toLocal();
  final isToday =
      local.year == reference.year &&
      local.month == reference.month &&
      local.day == reference.day;
  if (isToday) {
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
  final dayMonth = '${local.day} ${_months[local.month - 1]}';
  return local.year == reference.year ? dayMonth : '$dayMonth ${local.year}';
}
