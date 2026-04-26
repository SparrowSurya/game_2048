
/// Returns a function to generate endless integer sequence.
int Function() intGenerator([int start = 0]) {
  int current = start;

  return () {
    return current++;
  };
}
