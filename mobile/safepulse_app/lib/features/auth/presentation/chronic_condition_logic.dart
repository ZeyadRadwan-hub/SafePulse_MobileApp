class ChronicConditionLogic {
  static List<String> toggleSelection(
    List<String> currentCodes,
    String tappedCode,
  ) {
    final normalizedTapped = tappedCode.trim().toLowerCase();
    final current = currentCodes.map((c) => c.trim().toLowerCase()).toList();

    if (normalizedTapped == 'none') {
      return current.contains('none') ? [] : ['none'];
    }

    final withoutNone = current.where((c) => c != 'none').toList();
    if (withoutNone.contains(normalizedTapped)) {
      withoutNone.remove(normalizedTapped);
    } else {
      withoutNone.add(normalizedTapped);
    }
    return withoutNone;
  }

  static bool isValidSelection(List<String> codes) {
    final normalized = codes.map((c) => c.trim().toLowerCase()).toSet();
    if (normalized.contains('none') && normalized.length > 1) {
      return false;
    }
    return true;
  }
}
