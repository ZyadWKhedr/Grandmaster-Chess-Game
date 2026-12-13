class SearchBudget {
  static const int defaultMaxNodes = 120000;

  final Stopwatch stopwatch;
  final int maxThinkMs;
  final int maxNodes;
  int nodesVisited = 0;
  bool aborted = false;

  SearchBudget({
    required this.stopwatch,
    required this.maxThinkMs,
    this.maxNodes = defaultMaxNodes,
  });

  bool checkAbort() {
    if (aborted) return true;
    nodesVisited++;
    if ((nodesVisited & 1023) == 0) {
      if (stopwatch.elapsedMilliseconds >= maxThinkMs ||
          nodesVisited >= maxNodes) {
        aborted = true;
      }
    }
    return aborted;
  }
}
