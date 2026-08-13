/// Represents a single hard disk size option and the rules used to decide
/// when to warn the user that their selected data is close to / exceeding
/// this tier's capacity.
///
/// All numeric values are in GB.
class HardDiskTier {
  /// Stable id, not shown to the user. Useful as a key/identifier.
  final String id;

  /// easy_localization key for the display label (e.g. "500 GB", "1 TB").
  /// Add the matching translation to en.json / ar.json under
  /// `storageWarning.tier.<key>`.
  final String labelTrKey;
  /// Nominal / labeled capacity of this disk (what's printed on the box).
  final double capacityGb;

  /// Realistic usable capacity once formatted/OS overhead is accounted for.
  /// Hardcoded on purpose — edit these numbers as you see fit.
  final double usableGb;

  // /// Start showing the warning this many GB *before* [capacityGb] is reached.
  // final double warningBeforeGb;

  /// Keep showing the warning this many GB *after* [capacityGb] is passed.
  final double warningAfterGb;

  const HardDiskTier({
    required this.id,
    required this.labelTrKey,
    required this.capacityGb,
    required this.usableGb,
    // required this.warningBeforeGb,
    required this.warningAfterGb,
  });

  double get warningBeforeGb => capacityGb - usableGb - warningAfterGb;

  double get warningRangeStart => capacityGb - warningBeforeGb;

  double get warningRangeEnd => capacityGb + warningAfterGb;

  bool isInWarningRange(double sizeGb) =>
      sizeGb >= warningRangeStart && sizeGb <= warningRangeEnd;
}

/// -----------------------------------------------------------------------
/// EDIT THIS LIST to add, remove, or tweak hard disk tiers.
///
/// Keep it sorted ascending by [capacityGb] — the widget uses list order to
/// figure out which tier to recommend "next" when the current one is too
/// small (e.g. matches the 500 GB warning range -> recommends the 1 TB
/// entry that follows it in this list).
/// -----------------------------------------------------------------------
const List<HardDiskTier> kHardDiskTiers = [
  HardDiskTier(
    id: 'hdd_250gb',
    labelTrKey: 'storageWarning.tier.250gb',
    capacityGb: 250,
    usableGb: 232,
    warningAfterGb: 5,
  ),
  HardDiskTier(
    id: 'hdd_500gb',
    labelTrKey: 'storageWarning.tier.500gb',
    capacityGb: 500,
    usableGb: 465,
    warningAfterGb: 15,
  ),
  HardDiskTier(
    id: 'hdd_1tb',
    labelTrKey: 'storageWarning.tier.1tb',
    capacityGb: 1000,
    usableGb: 930,
    warningAfterGb: 30,
  ),
  HardDiskTier(
    id: 'hdd_2tb',
    labelTrKey: 'storageWarning.tier.2tb',
    capacityGb: 2000,
    usableGb: 1863,
    warningAfterGb: 50,
  ),
  HardDiskTier(
    id: 'hdd_4tb',
    labelTrKey: 'storageWarning.tier.4tb',
    capacityGb: 4000,
    usableGb: 3726,
    warningAfterGb: 100,
  ),
];
