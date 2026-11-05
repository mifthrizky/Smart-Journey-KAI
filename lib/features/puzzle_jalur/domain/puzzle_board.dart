import 'dart:collection';

enum TrackDirection { north, east, south, west }

extension TrackDirectionData on TrackDirection {
  int get bit => 1 << index;
  int get rowDelta => switch (this) {
    TrackDirection.north => -1,
    TrackDirection.south => 1,
    _ => 0,
  };
  int get columnDelta => switch (this) {
    TrackDirection.east => 1,
    TrackDirection.west => -1,
    _ => 0,
  };
  TrackDirection get opposite =>
      TrackDirection.values[(index + 2) % TrackDirection.values.length];
}

enum RailRushTrackShape { empty, straight, curve }

class RailRushTile {
  const RailRushTile({
    required this.shape,
    required this.rotation,
    required this.solutionRotation,
    required this.palette,
    required this.onSolutionPath,
  });
  final RailRushTrackShape shape;
  final int rotation;
  final int solutionRotation;
  final int palette;
  final bool onSolutionPath;

  bool get isEmpty => shape == RailRushTrackShape.empty;
  bool get isCorrect => !onSolutionPath || rotation == solutionRotation;
  int get connections {
    if (isEmpty) return 0;
    final base = shape == RailRushTrackShape.straight
        ? TrackDirection.east.bit | TrackDirection.west.bit
        : TrackDirection.west.bit | TrackDirection.south.bit;
    return rotateMask(base, rotation);
  }

  RailRushTile withRotation(int value) => RailRushTile(
    shape: shape,
    rotation: value % 4,
    solutionRotation: solutionRotation,
    palette: palette,
    onSolutionPath: onSolutionPath,
  );
  RailRushTile rotate() => isEmpty ? this : withRotation(rotation + 1);
}

class RailRushLevel {
  const RailRushLevel({
    required this.id,
    required this.city,
    required this.path,
    required this.baseBoard,
    required this.sceneAsset,
  });
  final int id;
  final String city;
  final List<int> path;
  final List<RailRushTile> baseBoard;
  final String sceneAsset;
}

class RailRushBrokenEdge {
  const RailRushBrokenEdge({
    required this.tileIndex,
    required this.direction,
    this.neighborIndex,
  });

  final int tileIndex;
  final TrackDirection direction;
  final int? neighborIndex;
}

class RailRushRouteAnalysis {
  const RailRushRouteAnalysis({
    required this.reachableTiles,
    required this.brokenEdges,
    required this.finalPath,
  });

  final Set<int> reachableTiles;
  final List<RailRushBrokenEdge> brokenEdges;
  final List<int>? finalPath;

  bool get isValid => finalPath != null;
  Set<int> get brokenTileIndices {
    final result = {for (final edge in brokenEdges) edge.tileIndex};
    for (final edge in brokenEdges) {
      final neighbor = edge.neighborIndex;
      if (neighbor != null) result.add(neighbor);
    }
    return result;
  }
}

class RailRushPerformance {
  const RailRushPerformance({
    required this.score,
    required this.stars,
    required this.points,
  });
  final int score;
  final int stars;
  final int points;
}

class RailRushBoardState {
  RailRushBoardState._({required this.level, required List<RailRushTile> tiles})
    : tiles = List<RailRushTile>.of(tiles),
      minimumMoves = minimumRotationMoves(tiles, level);

  factory RailRushBoardState.seeded(RailRushLevel level, int seed) =>
      RailRushBoardState._(
        level: level,
        tiles: generateInitialRotations(level, seed),
      );

  final RailRushLevel level;
  final List<RailRushTile> tiles;
  final int minimumMoves;
  int moves = 0;
  int hintsUsed = 0;
  int combo = 0;
  int maxCombo = 0;

  bool get isSolved => validateRoute(tiles) != null;
  bool get canUseHint => hintsUsed < 3 && !isSolved;

  bool rotate(int index) {
    if (index < 0 || index >= tiles.length || tiles[index].isEmpty) {
      return false;
    }
    final wasCorrect = tiles[index].onSolutionPath && tiles[index].isCorrect;
    tiles[index] = tiles[index].rotate();
    moves++;
    final isCorrect = tiles[index].onSolutionPath && tiles[index].isCorrect;
    if (isCorrect && !wasCorrect) {
      combo++;
      if (combo > maxCombo) maxCombo = combo;
    } else if (!isCorrect) {
      combo = 0;
    }
    return true;
  }

  int? useHint() {
    if (!canUseHint) return null;
    hintsUsed++;
    for (final index in level.path) {
      if (!tiles[index].isCorrect) return index;
    }
    return null;
  }

  int clockwiseTurnsToSolution(int index) =>
      (tiles[index].solutionRotation - tiles[index].rotation + 4) % 4;

  List<int>? validate() => validateRoute(tiles);
  Set<int> brokenTiles() => findBrokenTiles(tiles, level);
}

int rotateMask(int mask, [int turns = 1]) {
  final normalized = ((turns % 4) + 4) % 4;
  return ((mask << normalized) | (mask >> (4 - normalized))) & 0xF;
}

int? getNeighbor(int index, TrackDirection direction, [int dimension = 4]) {
  final row = index ~/ dimension;
  final column = index % dimension;
  final nextRow = row + direction.rowDelta;
  final nextColumn = column + direction.columnDelta;
  if (nextRow < 0 ||
      nextRow >= dimension ||
      nextColumn < 0 ||
      nextColumn >= dimension) {
    return null;
  }
  return nextRow * dimension + nextColumn;
}

List<int>? validateRoute(
  List<RailRushTile> board, {
  int start = 0,
  int goal = 15,
}) => analyzeRoute(board, start: start, goal: goal).finalPath;

RailRushRouteAnalysis analyzeRoute(
  List<RailRushTile> board, {
  int start = 0,
  int goal = 15,
}) {
  if (board.length != 16) {
    return const RailRushRouteAnalysis(
      reachableTiles: {},
      brokenEdges: [],
      finalPath: null,
    );
  }
  final brokenEdges = <RailRushBrokenEdge>[];
  final hasEntrance = board[start].connections & TrackDirection.west.bit != 0;
  if (!hasEntrance) {
    brokenEdges.add(
      RailRushBrokenEdge(tileIndex: start, direction: TrackDirection.west),
    );
    return RailRushRouteAnalysis(
      reachableTiles: const {},
      brokenEdges: brokenEdges,
      finalPath: null,
    );
  }
  final queue = Queue<int>()..add(start);
  final previous = <int, int?>{start: null};
  while (queue.isNotEmpty) {
    final current = queue.removeFirst();
    for (final direction in TrackDirection.values) {
      if (board[current].connections & direction.bit == 0) continue;
      final next = getNeighbor(current, direction);
      final isExpectedExit =
          current == goal && direction == TrackDirection.east;
      final isExpectedEntrance =
          current == start && direction == TrackDirection.west;
      if (next == null) {
        if (!isExpectedExit && !isExpectedEntrance) {
          brokenEdges.add(
            RailRushBrokenEdge(tileIndex: current, direction: direction),
          );
        }
        continue;
      }
      if (board[next].connections & direction.opposite.bit == 0) {
        brokenEdges.add(
          RailRushBrokenEdge(
            tileIndex: current,
            direction: direction,
            neighborIndex: next,
          ),
        );
        continue;
      }
      if (previous.containsKey(next)) {
        continue;
      }
      previous[next] = current;
      queue.add(next);
    }
  }
  final hasExit = board[goal].connections & TrackDirection.east.bit != 0;
  List<int>? route;
  if (previous.containsKey(goal) && hasExit) {
    final result = <int>[];
    int? cursor = goal;
    while (cursor != null) {
      result.add(cursor);
      cursor = previous[cursor];
    }
    route = result.reversed.toList(growable: false);
  } else if (previous.containsKey(goal) && !hasExit) {
    brokenEdges.add(
      RailRushBrokenEdge(tileIndex: goal, direction: TrackDirection.east),
    );
  }
  return RailRushRouteAnalysis(
    reachableTiles: previous.keys.toSet(),
    brokenEdges: brokenEdges,
    finalPath: route,
  );
}

Set<int> findBrokenTiles(List<RailRushTile> board, RailRushLevel level) {
  final broken = analyzeRoute(board).brokenTileIndices;
  broken.addAll(level.path.where((index) => !board[index].isCorrect));
  return broken;
}

int minimumRotationMoves(List<RailRushTile> board, RailRushLevel level) =>
    level.path.fold(
      0,
      (sum, index) =>
          sum + (board[index].solutionRotation - board[index].rotation + 4) % 4,
    );

RailRushPerformance calculatePerformance({
  required int moves,
  required int minimumMoves,
  required double remainingSeconds,
  required int maxCombo,
  required int hintsUsed,
}) {
  final efficiency = minimumMoves == 0
      ? 60.0
      : (minimumMoves / moves.clamp(minimumMoves, 1 << 30) * 60).clamp(0, 60);
  final time = (remainingSeconds / 60 * 40).clamp(0, 40);
  final comboBonus = ((maxCombo - 1) * 2).clamp(0, 10);
  final score = (efficiency + time + comboBonus - hintsUsed * 12)
      .clamp(0, 110)
      .round();
  final stars = score >= 80 ? 3 : (score >= 55 ? 2 : 1);
  return RailRushPerformance(
    score: score,
    stars: stars,
    points: stars == 3 ? 80 : (stars == 2 ? 50 : 30),
  );
}

String dailySeedUtc([DateTime? date]) =>
    (date ?? DateTime.now()).toUtc().toIso8601String().substring(0, 10);

int hashSeed(String text) {
  var hash = 0x811C9DC5;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

class _SeededRandom {
  _SeededRandom(int seed) : _value = seed & 0xFFFFFFFF;
  int _value;
  int nextInt(int max) {
    _value = (_value + 0x6D2B79F5) & 0xFFFFFFFF;
    var value = _value;
    value = ((value ^ (value >> 15)) * (value | 1)) & 0xFFFFFFFF;
    value ^= value + (((value ^ (value >> 7)) * (value | 61)) & 0xFFFFFFFF);
    value &= 0xFFFFFFFF;
    return ((value ^ (value >> 14)) & 0xFFFFFFFF) % max;
  }
}

List<RailRushTile> generateInitialRotations(RailRushLevel level, int seed) {
  final random = _SeededRandom(seed);
  var board = level.baseBoard;
  for (var attempt = 0; attempt < 40; attempt++) {
    board = [
      for (final tile in level.baseBoard)
        tile.isEmpty ? tile : tile.withRotation(random.nextInt(4)),
    ];
    final wrong = level.path.where((index) => !board[index].isCorrect).length;
    if (wrong >= 3 &&
        minimumRotationMoves(board, level) > 0 &&
        validateRoute(board) == null) {
      return board;
    }
  }
  board = List<RailRushTile>.of(level.baseBoard);
  for (final index in level.path.take(3)) {
    board[index] = board[index].withRotation(board[index].solutionRotation + 1);
  }
  return board;
}

TrackDirection _directionBetween(int from, int to) {
  if (to == from - 4) return TrackDirection.north;
  if (to == from + 1) return TrackDirection.east;
  if (to == from + 4) return TrackDirection.south;
  return TrackDirection.west;
}

(RailRushTrackShape, int) _definitionForMask(int mask) {
  if (mask == TrackDirection.east.bit | TrackDirection.west.bit) {
    return (RailRushTrackShape.straight, 0);
  }
  if (mask == TrackDirection.north.bit | TrackDirection.south.bit) {
    return (RailRushTrackShape.straight, 1);
  }
  final base = TrackDirection.west.bit | TrackDirection.south.bit;
  for (var rotation = 0; rotation < 4; rotation++) {
    if (rotateMask(base, rotation) == mask) {
      return (RailRushTrackShape.curve, rotation);
    }
  }
  throw StateError('Unsupported Rail Rush mask $mask');
}

RailRushLevel _makeLevel(int id, String city, List<int> path, Set<int> empty) {
  final pathSet = path.toSet();
  final random = _SeededRandom(9000 + id);
  final tiles = List<RailRushTile>.generate(16, (index) {
    if (empty.contains(index)) {
      return const RailRushTile(
        shape: RailRushTrackShape.empty,
        rotation: 0,
        solutionRotation: 0,
        palette: 0,
        onSolutionPath: false,
      );
    }
    if (pathSet.contains(index)) {
      final at = path.indexOf(index);
      final incoming = at == 0
          ? TrackDirection.west
          : _directionBetween(index, path[at - 1]);
      final outgoing = at == path.length - 1
          ? TrackDirection.east
          : _directionBetween(index, path[at + 1]);
      final definition = _definitionForMask(incoming.bit | outgoing.bit);
      return RailRushTile(
        shape: definition.$1,
        rotation: definition.$2,
        solutionRotation: definition.$2,
        palette: (index + id) % 3,
        onSolutionPath: true,
      );
    }
    final shape = random.nextInt(2) == 0
        ? RailRushTrackShape.straight
        : RailRushTrackShape.curve;
    final rotation = random.nextInt(4);
    return RailRushTile(
      shape: shape,
      rotation: rotation,
      solutionRotation: rotation,
      palette: (index + id) % 3,
      onSolutionPath: false,
    );
  });
  return RailRushLevel(
    id: id,
    city: city,
    path: path,
    baseBoard: tiles,
    sceneAsset: 'assets/images/games/puzzle_jalur/v2/level_${id}_scene.webp',
  );
}

final List<RailRushLevel> railRushLevels = [
  _makeLevel(1, 'Jakarta', const [0, 1, 2, 6, 10, 11, 15], const {4, 8}),
  _makeLevel(
    2,
    'Cirebon',
    const [0, 4, 5, 6, 2, 3, 7, 11, 15],
    const {8, 12, 14},
  ),
  _makeLevel(
    3,
    'Tegal',
    const [0, 1, 5, 9, 10, 6, 7, 11, 15],
    const {3, 4, 8, 12},
  ),
  _makeLevel(
    4,
    'Purwokerto',
    const [0, 4, 8, 9, 5, 6, 10, 14, 15],
    const {2, 3, 7, 11, 12},
  ),
  _makeLevel(
    5,
    'Yogyakarta',
    const [0, 1, 2, 6, 5, 9, 13, 14, 10, 11, 15],
    const {3, 4, 7, 8, 12},
  ),
];
