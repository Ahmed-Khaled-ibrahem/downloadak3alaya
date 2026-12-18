/// The hard disks that customers usually have.
enum DiskSize {
  gb250('250 GB', usableGb: 232),
  gb500('500 GB', usableGb: 465),
  tb1('1 TB', usableGb: 930),
  tb2('2 TB', usableGb: 1863),
  tb4('4 TB', usableGb: 3726);

  const DiskSize(this.label, {required this.usableGb});

  /// The size printed on the disk. The same in both languages.
  final String label;

  /// What a computer shows for an empty disk. It is less than the label,
  /// because manufacturers count 1000 bytes as a kilobyte, not 1024.
  final double usableGb;

  /// The smallest disk with room for [sizeGb], or null if there is none.
  static DiskSize? smallestFor(double sizeGb) =>
      values.where((disk) => sizeGb <= disk.usableGb).firstOrNull;
}
