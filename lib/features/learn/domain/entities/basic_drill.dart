class BasicDrill {
  final String title;
  final String instruction;
  final String fen;
  final String expectedUci;
  const BasicDrill(this.title, this.instruction, this.fen, this.expectedUci);
}

const basicChessDrills = [
  BasicDrill(
    '1. Piece Movement (Knight)',
    'Knights jump in an L-shape over other pieces. Move the White Knight from g1 to f3.',
    '4k3/8/8/8/8/8/8/4K1N1 w - - 0 1',
    'g1f3',
  ),
  BasicDrill(
    '2. Capturing Pieces',
    'Capture the undefended Black Rook on d5 with your White Bishop.',
    '4k3/8/8/3r4/8/1B6/8/4K3 w - - 0 1',
    'b3d5',
  ),
  BasicDrill(
    '3. Delivering Check',
    'Put the Black King in check using your Rook on a1.',
    '4k3/8/8/8/8/8/8/R3K3 w - - 0 1',
    'a1a8',
  ),
  BasicDrill(
    '4. Castling Kingside',
    'Castle your King to safety! Move your King two squares from e1 to g1.',
    '4k3/8/8/8/8/8/8/4K2R w K - 0 1',
    'e1g1',
  ),
  BasicDrill(
    '5. En Passant',
    'Black just pushed d7-d5. Capture en passant with your e5 pawn to d6!',
    '4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1',
    'e5d6',
  ),
];
