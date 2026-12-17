class SmartBeaconTier {
  int minSpeed;
  int intervalSec;
  String symbol;

  int minDistM;

  int minTurnDeg;

  SmartBeaconTier({
    this.minSpeed = 0,
    this.intervalSec = 60,
    this.symbol = '',
    this.minDistM = 0,
    this.minTurnDeg = 0,
  });

  SmartBeaconTier copy() => SmartBeaconTier(
        minSpeed: minSpeed,
        intervalSec: intervalSec,
        symbol: symbol,
        minDistM: minDistM,
        minTurnDeg: minTurnDeg,
      );

  Map<String, dynamic> toJson() => {
        'minSpeed': minSpeed,
        'intervalSec': intervalSec,
        'symbol': symbol,
        'minDistM': minDistM,
        'minTurnDeg': minTurnDeg,
      };

  factory SmartBeaconTier.fromJson(Map<String, dynamic> j) => SmartBeaconTier(
        minSpeed: ((j['minSpeed'] as num?) ?? 0).toInt(),
        intervalSec: ((j['intervalSec'] as num?) ?? 60).toInt(),
        symbol: (j['symbol'] as String?) ?? '',
        minDistM: ((j['minDistM'] as num?) ?? 0).toInt(),
        minTurnDeg: ((j['minTurnDeg'] as num?) ?? 0).toInt(),
      );
}
