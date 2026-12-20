class SatTransponder {
  final String match;

  final String name;

  final double upMhz;
  final double downMhz;

  final String tone;

  final String mode;

  final bool invert;

  final String note;

  const SatTransponder({
    required this.match,
    required this.name,
    required this.upMhz,
    required this.downMhz,
    this.tone = '',
    this.mode = 'FM',
    this.invert = false,
    this.note = '',
  });

  bool get isAprs => mode == 'AFSK 1200';
}

const List<SatTransponder> kSatTransponders = [
  SatTransponder(
    match: 'ISS',
    name: 'APRS digipeater',
    upMhz: 145.825,
    downMhz: 145.825,
    mode: 'AFSK 1200',
    note: 'Path ARISS',
  ),
  SatTransponder(
    match: 'ISS',
    name: 'Voice (FM)',
    upMhz: 145.200,
    downMhz: 145.800,
    tone: '67.0',
    note: 'Uplink varies by region (R2 144.490)',
  ),
  SatTransponder(
    match: 'NO-84',
    name: 'APRS digipeater',
    upMhz: 145.825,
    downMhz: 145.825,
    mode: 'AFSK 1200',
  ),
  SatTransponder(
    match: 'PSAT',
    name: 'APRS digipeater',
    upMhz: 145.825,
    downMhz: 145.825,
    mode: 'AFSK 1200',
  ),
  SatTransponder(
    match: 'PCSAT',
    name: 'APRS digipeater',
    upMhz: 145.825,
    downMhz: 145.825,
    mode: 'AFSK 1200',
  ),
  SatTransponder(
    match: 'SO-50',
    name: 'FM voice',
    upMhz: 145.850,
    downMhz: 436.795,
    tone: '67.0',
  ),
  SatTransponder(
    match: 'AO-91',
    name: 'FM voice',
    upMhz: 435.250,
    downMhz: 145.960,
    tone: '67.0',
  ),
  SatTransponder(
    match: 'AO-92',
    name: 'FM voice',
    upMhz: 435.350,
    downMhz: 145.880,
    tone: '67.0',
  ),
  SatTransponder(
    match: 'PO-101',
    name: 'FM voice',
    upMhz: 437.500,
    downMhz: 145.900,
    tone: '141.3',
  ),
  SatTransponder(
    match: 'AO-27',
    name: 'FM voice',
    upMhz: 145.850,
    downMhz: 436.795,
  ),
  SatTransponder(
    match: 'CAS-4A',
    name: 'Linear (inverting)',
    upMhz: 435.220,
    downMhz: 145.860,
    mode: 'LSB/USB',
    invert: true,
  ),
  SatTransponder(
    match: 'CAS-4B',
    name: 'Linear (inverting)',
    upMhz: 435.280,
    downMhz: 145.925,
    mode: 'LSB/USB',
    invert: true,
  ),
];

List<SatTransponder> transpondersFor(String satName) {
  final n = satName.trim().toUpperCase();
  if (n.isEmpty) return const [];
  return [
    for (final t in kSatTransponders)
      if (n.contains(t.match)) t,
  ];
}
