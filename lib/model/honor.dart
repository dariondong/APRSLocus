class Honor {
  final String key;
  final String label;
  final String desc;
  final int colorValue;
  final String? iconName;
  final Map<String, String>? labels;
  final Map<String, String>? descs;
  final Map<String, String>? criteria;

  const Honor(
    this.key,
    this.label,
    this.desc, {
    required this.colorValue,
    this.iconName,
    this.labels,
    this.descs,
    this.criteria,
  });

  String labelOf(String lang) => labels?[lang] ?? labels?['en'] ?? label;

  String descOf(String lang) => descs?[lang] ?? descs?['en'] ?? desc;

  String criteriaOf(String lang) =>
      criteria?[lang] ?? criteria?['en'] ?? criteria?['zh'] ?? '';
}

const List<String> kHonorOrder = [
  'kaishan',
  'developer',
  'earlyMember',
  'mostBrain',
  'firstFix',
  'jadeGift',
  'sower',
  'iSelfReliant',
];
