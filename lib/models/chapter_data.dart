import 'package:flutter/material.dart';

enum ChapterStatus { locked, current, completed }

enum ClimaxType { hagglingTapTiming, patternMatch, timedReveal }

class JournalPage {
  final String title;
  final String illustrationAsset;
  final String loreText;

  const JournalPage({
    required this.title,
    required this.illustrationAsset,
    required this.loreText,
  });
}

class ChapterStory {
  final String introText;
  final String outroText;
  final String actionVerb;
  final Map<String, String> symbolNarrations;
  final List<String> lossFlavorText;
  final ClimaxType climaxMechanic;
  final JournalPage journalEntry;

  const ChapterStory({
    required this.introText,
    required this.outroText,
    required this.actionVerb,
    required this.symbolNarrations,
    required this.lossFlavorText,
    required this.climaxMechanic,
    required this.journalEntry,
  });
}

class Chapter {
  final int index;
  final String name;
  final String storyHook;
  ChapterStatus status;
  final Color? themeColor;
  final ChapterStory story;
  final List<String> symbols;
  final int winsToUnlock;
  final int energyCost;
  final double difficulty;

  Chapter({
    required this.index,
    required this.name,
    required this.storyHook,
    required this.status,
    this.themeColor,
    required this.story,
    required this.symbols,
    this.winsToUnlock = 2,
    this.energyCost = 1,
    this.difficulty = 1.0,
  });

  String get actionVerb => story.actionVerb;
  Map<String, String> get symbolNarrations => story.symbolNarrations;
  Map<String, String> get winNarrations => story.symbolNarrations;
  List<String> get lossFlavorText => story.lossFlavorText;
  String get introText => story.introText;
  String get outroText => story.outroText;
  ClimaxType get climaxMechanic => story.climaxMechanic;
  JournalPage get journalEntry => story.journalEntry;
}

List<Chapter> chapters = [
  Chapter(
    index: 1,
    name: 'Savanna Dawn',
    storyHook: 'The trail begins where the grass meets first light.',
    status: ChapterStatus.completed,
    story: ChapterStory(
      introText: 'Somewhere ahead, the herds are gathering.',
      outroText:
          'You followed the herd to the river\'s bend. The port lies beyond it, they say.',
      actionVerb: 'forage',
      symbolNarrations: {
        '🌳': 'The acacias shade a quiet start.',
        '💧': 'The herd gathers at the water — the morning is good.',
        '🦓': 'Stripes flash, the path holds.',
        '☀️': 'First light warms the grass where you stand.',
        '🌰': 'Seeds fall into your pack like a small blessing.',
      },
      lossFlavorText: [
        'The grass stays quiet this time.',
        'Only wind moves through the acacia.',
      ],
      climaxMechanic: ClimaxType.patternMatch,
      journalEntry: JournalPage(
        title: 'Savanna dawn',
        illustrationAsset: 'journal/savanna_dawn.png',
        loreText:
            'Herds have crossed this plain for longer than any trail has been walked.',
      ),
    ),
    symbols: ['🌳', '💧', '🦓', '☀️', '🌰'],
    energyCost: 1,
    difficulty: 1.0,
  ),
  Chapter(
    index: 2,
    name: 'The River Crossing',
    storyHook:
        'The river runs fast here. Cross well, and the coast is only a day\'s walk.',
    status: ChapterStatus.completed,
    story: ChapterStory(
      introText: 'Cross well, and the coast is only a day\'s walk.',
      outroText:
          'Dry-footed and lighter, you reach the far bank. Salt air already on the wind.',
      actionVerb: 'ford',
      symbolNarrations: {
        '🛶': 'You cross clean — not a drop lost.',
        '🪨': 'Stone holds steady under your weight.',
        '🐟': 'A fish darts and a promise follows.',
        '🌉': 'The bridge waits where the river is calm.',
        '🏮': 'Lanterns line the way, soft against the current.',
      },
      lossFlavorText: [
        'The current takes more than it gives today.',
        'The water shifts and keeps its secrets.',
      ],
      climaxMechanic: ClimaxType.timedReveal,
      journalEntry: JournalPage(
        title: 'The river crossing',
        illustrationAsset: 'journal/river_crossing.png',
        loreText: 'Traders say the river changes its mind twice a year.',
      ),
    ),
    symbols: ['🛶', '🪨', '🐟', '🌉', '🏮'],
    energyCost: 1,
    difficulty: 1.0,
  ),
  Chapter(
    index: 3,
    name: 'The Coastal Port',
    storyHook:
        'Ships from three coasts dock here. Trade well, and word of you travels with them.',
    status: ChapterStatus.current,
    story: ChapterStory(
      introText: 'Ships from three coasts dock here.',
      outroText:
          'Your name is spoken at the docks now. A trader from the highlands wants to meet you.',
      actionVerb: 'trade',
      symbolNarrations: {
        '🐚': 'The harbor fills with pearls — merchants take notice.',
        '🫙': 'Spices change hands in a rush of color.',
        '🧵': 'Fine cloth is rolled into a new story.',
        '⚓': 'Anchors find purchase and trust deepens.',
        '🧭': 'A compass points toward a richer route.',
      },
      lossFlavorText: [
        'No buyers today. The tide will bring others tomorrow.',
        'The port hushes while ships wait beyond the reef.',
      ],
      climaxMechanic: ClimaxType.hagglingTapTiming,
      journalEntry: JournalPage(
        title: 'The coastal port',
        illustrationAsset: 'journal/coastal_port.png',
        loreText:
            'Three coasts, one harbor — the port has never turned a ship away.',
      ),
    ),
    symbols: ['🐚', '🫙', '🧵', '⚓', '🧭'],
    energyCost: 1,
    difficulty: 1.2,
  ),
  Chapter(
    index: 4,
    name: 'The Highland Forest',
    storyHook:
        'The trader\'s directions lead uphill, into trees older than the trail itself.',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText:
          'The trader\'s directions lead uphill, into trees older than the trail itself.',
      outroText:
          'Past the treeline, smoke rises from a night-market you weren\'t told about.',
      actionVerb: 'gather',
      symbolNarrations: {
        '🌲': 'The old carving answers — the forest remembers your name.',
        '🪵': 'A totem marker guides your hand.',
        '🌫️': 'Mist parts for a moment, then hides you again.',
        '🪶': 'Feathers whisper of spirits watching close.',
        '🌊': 'A forest stream cools the air and your heartbeat.',
      },
      lossFlavorText: [
        'The mist keeps its secrets a while longer.',
        'The forest holds still and watches you pass.',
      ],
      climaxMechanic: ClimaxType.patternMatch,
      journalEntry: JournalPage(
        title: 'The highland forest',
        illustrationAsset: 'journal/highland_forest.png',
        loreText:
            'No two carvings in this forest are the same — each one marks a story, not just a path.',
      ),
    ),
    symbols: ['🌲', '🪵', '🌫️', '🪶', '🌊'],
    energyCost: 2,
    difficulty: 1.4,
  ),
  Chapter(
    index: 5,
    name: 'Jungle Temple Ruins',
    storyHook: 'Ancient symbols hide secret rewards',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'The ruins whisper beneath thick vines.',
      outroText: 'The temple keeps one more secret for the trail ahead.',
      actionVerb: 'search',
      symbolNarrations: {
        '🗿': 'Stone eyes blink open — the temple remembers you.',
        '🌿': 'The canopy parts and light pours through.',
        '🎭': 'A face from another age smiles in your palm.',
      },
      lossFlavorText: [
        'The ruins keep their breathing quiet.',
        'Leaves swallow what might have been.',
      ],
      climaxMechanic: ClimaxType.patternMatch,
      journalEntry: JournalPage(
        title: 'Jungle temple ruins',
        illustrationAsset: 'journal/jungle_temple.png',
        loreText: 'Ancient halls are only patient if you listen.',
      ),
    ),
    symbols: ['🗿', '🌿', '🎭'],
    energyCost: 2,
    difficulty: 1.5,
  ),
  Chapter(
    index: 6,
    name: 'Volcanic Forge',
    storyHook: 'Heat the iron, strike the win',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'Fire and stone shape what the trail will remember.',
      outroText: 'Molten luck cools into a new treasure.',
      actionVerb: 'strike',
      symbolNarrations: {
        '🔥': 'The spark catches — something new is born.',
        '⚒️': 'The ring that follows is a kind of music.',
        '⚔️': 'Edge true, temper held — a maker\'s pride.',
      },
      lossFlavorText: [
        'The fire burns without yielding a shape.',
        'Another draft of air, another cold fold.',
      ],
      climaxMechanic: ClimaxType.hagglingTapTiming,
      journalEntry: JournalPage(
        title: 'Volcanic forge',
        illustrationAsset: 'journal/volcanic_forge.png',
        loreText: 'Heat and hammer teach patience in every strike.',
      ),
    ),
    symbols: ['🔥', '⚒️', '⚔️'],
    energyCost: 2,
    difficulty: 1.6,
  ),
  Chapter(
    index: 7,
    name: 'Northern Lights',
    storyHook: 'Chase auroras for frozen fortunes',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'Cold skies crackle with color.',
      outroText: 'The aurora fades, but what it left behind stays warm.',
      actionVerb: 'chase',
      symbolNarrations: {
        '🌌': 'The sky gives up a ribbon you can almost hold.',
        '❄️': 'Clear and cold — the lake keeps its word.',
        '🌨️': 'White out, white in — the drift hides a prize.',
      },
      lossFlavorText: [
        'The lights remain veiled behind grey cloud.',
        'Cold opens no doors tonight.',
      ],
      climaxMechanic: ClimaxType.timedReveal,
      journalEntry: JournalPage(
        title: 'Northern lights',
        illustrationAsset: 'journal/northern_lights.png',
        loreText: 'The chill sky rewards those who follow its pulse.',
      ),
    ),
    symbols: ['🌌', '❄️', '🌨️'],
    energyCost: 2,
    difficulty: 1.7,
  ),
  Chapter(
    index: 8,
    name: 'Sky Citadel',
    storyHook: 'Float above the clouds on winning reels',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'The citadel hangs between wind and cloud.',
      outroText: 'You step down lighter than when you arrived.',
      actionVerb: 'ascend',
      symbolNarrations: {
        '☁️': 'A step onto something lighter than breath.',
        '🪽': 'Wind writes a promise on your sleeves.',
        '🏰': 'Spire above mist — foothold found.',
      },
      lossFlavorText: [
        'The updraft falters and you are left standing.',
        'Below, the world keeps spinning without you.',
      ],
      climaxMechanic: ClimaxType.hagglingTapTiming,
      journalEntry: JournalPage(
        title: 'Sky citadel',
        illustrationAsset: 'journal/sky_citadel.png',
        loreText: 'High places are rarely quiet, and never without a view.',
      ),
    ),
    symbols: ['☁️', '🪽', '🏰'],
    energyCost: 3,
    difficulty: 1.8,
  ),
  Chapter(
    index: 9,
    name: 'Moonlit Garden',
    storyHook: 'Blooming combos unlock midnight prizes',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'The garden wakes when the moon is full.',
      outroText: 'Petals close, but the memory flowers on.',
      actionVerb: 'cultivate',
      symbolNarrations: {
        '🌸': 'Something opens only after dark.',
        '🌙': 'Silver spills into the soil — the garden answers.',
        '🌱': 'Tiny worlds hold the morning\'s fortune.',
      },
      lossFlavorText: [
        'The garden exhales and stays quiet.',
        'Petals close before you name what you saw.',
      ],
      climaxMechanic: ClimaxType.patternMatch,
      journalEntry: JournalPage(
        title: 'Moonlit garden',
        illustrationAsset: 'journal/moonlit_garden.png',
        loreText: 'Night blooms in its own time, not when you command it.',
      ),
    ),
    symbols: ['🌸', '🌙', '🌱'],
    energyCost: 3,
    difficulty: 1.9,
  ),
  Chapter(
    index: 10,
    name: 'Mystic Atlantis',
    storyHook: 'Sunken treasures await the worthy spin',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'The deep keeps a slow, bright watch.',
      outroText: 'The sea offers one more secret before you leave.',
      actionVerb: 'dredge',
      symbolNarrations: {
        '🔱': 'The deep yields a ruler\'s tool.',
        '✨': 'Old salt still glows if you know where to look.',
        '🌊': 'The forest sways with what the waves left behind.',
      },
      lossFlavorText: [
        'The seabed gives up only sand.',
        'Pressure and dark keep their secrets this time.',
      ],
      climaxMechanic: ClimaxType.timedReveal,
      journalEntry: JournalPage(
        title: 'Mystic Atlantis',
        illustrationAsset: 'journal/mystic_atlantis.png',
        loreText: 'What is lost below can teach the surface how to wish.',
      ),
    ),
    symbols: ['🔱', '✨', '🌊'],
    energyCost: 3,
    difficulty: 2.0,
  ),
  Chapter(
    index: 11,
    name: 'Dragon Peak',
    storyHook: 'Scales and slots align for legendary wins',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'The peak draws every story and every step.',
      outroText: 'At the summit, even the wind feels like a coin.',
      actionVerb: 'climb',
      symbolNarrations: {
        '🦎': 'The mountain sheds something bright.',
        '🐲': 'Ember blooms at altitude — a forge without walls.',
        '🏔️': 'Air thin, view long — the horizon pays out.',
      },
      lossFlavorText: [
        'The ridge narrows and then turns away.',
        'A gust rearranges your plans.',
      ],
      climaxMechanic: ClimaxType.hagglingTapTiming,
      journalEntry: JournalPage(
        title: 'Dragon peak',
        illustrationAsset: 'journal/dragon_peak.png',
        loreText: 'Legends climb the same air currents you do.',
      ),
    ),
    symbols: ['🦎', '🐲', '🏔️'],
    energyCost: 3,
    difficulty: 2.2,
  ),
  Chapter(
    index: 12,
    name: 'Fortune Crown',
    storyHook: 'Claim your crown as the ultimate spinner',
    status: ChapterStatus.locked,
    story: ChapterStory(
      introText: 'The final stretch is steep, but the road is wide.',
      outroText:
          'You stand among crowns now, the trail behind you still humming.',
      actionVerb: 'claim',
      symbolNarrations: {
        '👑': 'The trail ends — and the circle opens.',
        '💰': 'Purse full, road clear — the world loosens its belt.',
        '⭐': 'Something above nods at something below.',
      },
      lossFlavorText: [
        'The last step is the steepest.',
        'Fortune keeps its final word in its fist.',
      ],
      climaxMechanic: ClimaxType.hagglingTapTiming,
      journalEntry: JournalPage(
        title: 'Fortune crown',
        illustrationAsset: 'journal/fortune_crown.png',
        loreText: 'A crown is only heavy if you are not ready to wear it.',
      ),
    ),
    symbols: ['👑', '💰', '⭐'],
    energyCost: 4,
    difficulty: 2.5,
  ),
];
