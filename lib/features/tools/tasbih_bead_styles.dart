/// How the surface of a bead reacts to light, and which pattern it carries.
enum BeadMaterial {
  glass('Glass'),
  crystal('Crystal'),
  pearl('Pearl'),
  amber('Amber'),
  wood('Wood'),
  agate('Agate'),
  tigerEye('Tiger eye'),
  marble('Marble'),
  stone('Stone'),
  metal('Metal');

  const BeadMaterial(this.label);
  final String label;
}

/// One tasbih design. [base] and [accent] (veins, grain, bands or flecks) are
/// the colors of the real material, so they do not follow the app theme.
class BeadStyle {
  const BeadStyle(this.id, this.name, this.material, this.base, this.accent);

  /// Saved on the phone. Never change or reuse an id.
  final String id;
  final String name;
  final BeadMaterial material;

  /// 0xRRGGBB
  final int base, accent;
}

const beadStyles = <BeadStyle>[
  BeadStyle(
    'glass_emerald',
    'Emerald glass',
    BeadMaterial.glass,
    0x0E7A4E,
    0x5FE0A4,
  ),
  BeadStyle('glass_ruby', 'Ruby glass', BeadMaterial.glass, 0xA3142B, 0xFF6A6A),
  BeadStyle(
    'glass_sapphire',
    'Sapphire glass',
    BeadMaterial.glass,
    0x1A3FA0,
    0x6FA8FF,
  ),
  BeadStyle(
    'glass_violet',
    'Violet glass',
    BeadMaterial.glass,
    0x5B2A91,
    0xC08BFF,
  ),
  BeadStyle(
    'glass_smoke',
    'Smoke glass',
    BeadMaterial.glass,
    0x4A4642,
    0xB5AEA4,
  ),
  BeadStyle(
    'glass_clear',
    'Clear glass',
    BeadMaterial.glass,
    0xAFC4C6,
    0xFFFFFF,
  ),

  BeadStyle(
    'crystal_clear',
    'Clear crystal',
    BeadMaterial.crystal,
    0xC9D6DC,
    0xFFFFFF,
  ),
  BeadStyle(
    'crystal_rose',
    'Rose crystal',
    BeadMaterial.crystal,
    0xD98C9C,
    0xFFE0E4,
  ),
  BeadStyle(
    'crystal_aqua',
    'Aqua crystal',
    BeadMaterial.crystal,
    0x3FA3AE,
    0xC9FAFF,
  ),
  BeadStyle(
    'crystal_topaz',
    'Topaz crystal',
    BeadMaterial.crystal,
    0xC9821E,
    0xFFE3A0,
  ),
  BeadStyle(
    'crystal_black',
    'Black crystal',
    BeadMaterial.crystal,
    0x24262B,
    0x9AA2B0,
  ),

  BeadStyle(
    'pearl_white',
    'White pearl',
    BeadMaterial.pearl,
    0xF1EEE8,
    0xF3D9DE,
  ),
  BeadStyle(
    'pearl_cream',
    'Cream pearl',
    BeadMaterial.pearl,
    0xEBDCBE,
    0xF6E9CF,
  ),
  BeadStyle('pearl_pink', 'Pink pearl', BeadMaterial.pearl, 0xE7BFBB, 0xF7DDE6),
  BeadStyle('pearl_grey', 'Grey pearl', BeadMaterial.pearl, 0x98A0A6, 0xC4D2C8),
  BeadStyle(
    'pearl_black',
    'Black pearl',
    BeadMaterial.pearl,
    0x34383F,
    0x5F8278,
  ),

  BeadStyle(
    'amber_honey',
    'Honey amber',
    BeadMaterial.amber,
    0xD98A12,
    0xFFD166,
  ),
  BeadStyle(
    'amber_cognac',
    'Cognac amber',
    BeadMaterial.amber,
    0x9C4A0C,
    0xF09A36,
  ),
  BeadStyle(
    'amber_cherry',
    'Cherry amber',
    BeadMaterial.amber,
    0x7A1710,
    0xE2553A,
  ),
  BeadStyle(
    'amber_butter',
    'Butter amber',
    BeadMaterial.amber,
    0xE8BE62,
    0xFFF0BE,
  ),

  BeadStyle('wood_olive', 'Olive wood', BeadMaterial.wood, 0xC39A5E, 0x6E4A22),
  BeadStyle('wood_sandal', 'Sandalwood', BeadMaterial.wood, 0xC98F5A, 0x9A6033),
  BeadStyle('wood_rose', 'Rosewood', BeadMaterial.wood, 0x7E3423, 0x3B130D),
  BeadStyle('wood_ebony', 'Ebony wood', BeadMaterial.wood, 0x35291F, 0x130E0A),
  BeadStyle(
    'wood_walnut',
    'Walnut wood',
    BeadMaterial.wood,
    0x765033,
    0x3D2614,
  ),
  BeadStyle('wood_oud', 'Oud wood', BeadMaterial.wood, 0x5E4630, 0x1F140C),
  BeadStyle('wood_beech', 'Beech wood', BeadMaterial.wood, 0xE0BE92, 0xB98B5B),

  BeadStyle('agate_red', 'Red aqeeq', BeadMaterial.agate, 0x9E2414, 0xE07A4A),
  BeadStyle(
    'agate_brown',
    'Brown aqeeq',
    BeadMaterial.agate,
    0x6B3A1E,
    0xD9AE7E,
  ),
  BeadStyle(
    'agate_green',
    'Green aqeeq',
    BeadMaterial.agate,
    0x1F6B4F,
    0x9FD3B4,
  ),
  BeadStyle('agate_blue', 'Blue aqeeq', BeadMaterial.agate, 0x2C5C8C, 0xBAD6EA),
  BeadStyle(
    'agate_white',
    'White aqeeq',
    BeadMaterial.agate,
    0xDCD6CB,
    0xA9A092,
  ),
  BeadStyle(
    'agate_black',
    'Black aqeeq',
    BeadMaterial.agate,
    0x1E1D20,
    0x8F8A88,
  ),

  BeadStyle(
    'tiger_gold',
    'Golden tiger eye',
    BeadMaterial.tigerEye,
    0x6B3D10,
    0xE3A53C,
  ),
  BeadStyle(
    'tiger_blue',
    'Blue tiger eye',
    BeadMaterial.tigerEye,
    0x1E2F45,
    0x7FA3BF,
  ),
  BeadStyle(
    'tiger_red',
    'Red tiger eye',
    BeadMaterial.tigerEye,
    0x4E150E,
    0xC4573A,
  ),

  BeadStyle(
    'marble_white',
    'White marble',
    BeadMaterial.marble,
    0xEDEBE6,
    0x7F8285,
  ),
  BeadStyle(
    'marble_green',
    'Green marble',
    BeadMaterial.marble,
    0x1F5A46,
    0xBFD8C8,
  ),
  BeadStyle(
    'marble_black',
    'Black marble',
    BeadMaterial.marble,
    0x222224,
    0xD8D2C4,
  ),
  BeadStyle(
    'marble_pink',
    'Pink marble',
    BeadMaterial.marble,
    0xDDA9A0,
    0x8E4E4A,
  ),
  BeadStyle(
    'marble_beige',
    'Beige marble',
    BeadMaterial.marble,
    0xD9C6A5,
    0x8A6A43,
  ),
  BeadStyle(
    'marble_grey',
    'Grey marble',
    BeadMaterial.marble,
    0x84898C,
    0xE9EAEA,
  ),

  BeadStyle(
    'stone_turquoise',
    'Turquoise',
    BeadMaterial.stone,
    0x2FA8A3,
    0x4A3622,
  ),
  BeadStyle(
    'stone_lapis',
    'Lapis lazuli',
    BeadMaterial.stone,
    0x1D3A8A,
    0xD9B45A,
  ),
  BeadStyle('stone_jade', 'Jade', BeadMaterial.stone, 0x5FA777, 0x8CC79A),
  BeadStyle('stone_granite', 'Granite', BeadMaterial.stone, 0x8D8781, 0x2C2A2A),
  BeadStyle('stone_sand', 'Sandstone', BeadMaterial.stone, 0xC79A6B, 0x8A5A34),

  BeadStyle(
    'metal_silver',
    'Silver metal',
    BeadMaterial.metal,
    0xC4C8CC,
    0xFFFFFF,
  ),
  BeadStyle('metal_gold', 'Gold metal', BeadMaterial.metal, 0xD4A13A, 0xFFEBB0),
  BeadStyle(
    'metal_copper',
    'Copper metal',
    BeadMaterial.metal,
    0xB8683F,
    0xFFD2B0,
  ),
];

/// The design for a saved id. Falls back to the brand green marble.
BeadStyle beadStyleById(String? id) => beadStyles.firstWhere(
  (s) => s.id == id,
  orElse: () => beadStyles.firstWhere((s) => s.id == 'marble_green'),
);
