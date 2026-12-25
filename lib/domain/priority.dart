/// How urgent an item is, shown as zero, one or two flags.
enum Priority {
  none(0),
  oneFlag(1),
  twoFlags(2);

  const Priority(this.flags);

  /// Throws a [FormatException] unless [flags] is 0, 1 or 2.
  factory Priority.fromFlags(int flags) => values.firstWhere(
    (priority) => priority.flags == flags,
    orElse: () => throw FormatException('No such priority: $flags'),
  );

  /// The number that is saved.
  final int flags;
}
