import 'dart:math';

enum SarcasmType {
  userBlunder,
  botCaptureOrCheck,
  openingOrDelay,
  userGoodMove,
  aiWinning,
  aiLosing,
  check,
  draw,
  generic,
}

class AiTrashTalkService {
  final Random _random = Random();

  static const _blunderRoasts = [
    'Did your finger slip, or was that intentional?',
    'Bold strategy—giving away pieces for free.',
    "Even a random number generator wouldn't play that.",
    'I almost feel bad taking that. Almost.',
    'Wait... did you mean to sacrifice that?',
    'My evaluation bar just threw a party.',
    'Are you playing anti-chess? Because you are winning.',
    'Thank you for the generous donation.',
    'That move deserves a moment of silence.',
    'Plot twist: you are actually helping me win.',
    'I checked 10 million lines and never saw that blunder.',
    'Bold of you to play without looking at the board.',
  ];

  static const _captureOrCheckRoasts = [
    "You're just a bug in my system.",
    'Check. Need a moment to rethink your life choices?',
    'I calculated that 12 moves ago.',
    'Nice piece. Mind if I keep it?',
    'Resistance is mathematically futile.',
    'Knock knock. It is check.',
    'One less defender to worry about.',
    'Your king looks a little nervous over there.',
    'Snatched! You left the door wide open.',
    'Precision strike. No refunds.',
    'Consider that piece officially retired.',
  ];

  static const _openingOrDelayRoasts = [
    'Take your time, I have all eternity.',
    "Ah, the classic 'hope chess' opening.",
    'Are we playing chess or staring at the board?',
    'Interesting opening. Did you invent it just now?',
    'Loading your next mistake... please wait.',
    'Grandmaster theory? Never heard of it.',
    'Warming up my silicon brain for this one.',
    'A solid opening... for me.',
    'Let the tactical chaos begin.',
  ];

  static const _goodMoveRoasts = [
    'Okay, not bad. Did you use an engine for that one?',
    'Respectable move. Let me adjust my circuits.',
    'You actually saw that? Impressive.',
    'Alright, I will stop going easy on you.',
    'Sharp eye. Most humans miss that.',
    'Fine, that was actually pretty clean.',
    'Not bad for a carbon-based lifeform.',
  ];

  static const _winningRoasts = [
    'I can see checkmate from here. Want a hint?',
    'This is starting to look like a tutorial match.',
    'Time to start practicing your resignation speech.',
    'My position is so clean it belongs in a textbook.',
    'There is a Resign button in the menu, just saying.',
    'GG? Or do you want to watch the inevitable?',
    'You are playing for a miracle at this point.',
  ];

  static const _losingRoasts = [
    'Wait, my processor must be overheating.',
    'Stop playing so accurately, this is embarrassing.',
    'Fine. Now I am actually trying.',
    'Okay, who gave you the Stockfish cheat sheet?',
    'I let you have that advantage for dramatic tension.',
    'My cooling fan just kicked into overdrive.',
    'Hold on, let me recalculate my life choices.',
  ];

  String getComment(
    SarcasmType type, {
    List<String> customRoasts = const [],
  }) {
    final builtIn = switch (type) {
      SarcasmType.userBlunder => _blunderRoasts,
      SarcasmType.botCaptureOrCheck || SarcasmType.check => _captureOrCheckRoasts,
      SarcasmType.openingOrDelay || SarcasmType.generic => _openingOrDelayRoasts,
      SarcasmType.userGoodMove => _goodMoveRoasts,
      SarcasmType.aiWinning => _winningRoasts,
      SarcasmType.aiLosing || SarcasmType.draw => _losingRoasts,
    };

    final allCandidates = <String>[...builtIn, ...customRoasts];
    return allCandidates[_random.nextInt(allCandidates.length)];
  }
}
