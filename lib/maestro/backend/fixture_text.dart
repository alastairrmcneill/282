/// Copy used to populate fixtures. [long] swaps in pathological strings
/// (very long names, unbroken words, multi-paragraph text) so layouts get
/// exercised with the worst content users can realistically produce.
class FixtureText {
  final bool long;

  const FixtureText({required this.long});

  static const _firstNames = [
    'Isla', 'Callum', 'Eilidh', 'Fraser', 'Morag', 'Hamish', 'Kirsty', 'Euan', 'Mhairi', 'Lachlan', //
    'Ailsa', 'Ruaridh', 'Catriona', 'Angus', 'Fiona', 'Iain', 'Skye', 'Duncan', 'Shona', 'Alasdair',
  ];

  static const _lastNames = [
    'MacDonald', 'Campbell', 'Fraser', 'Mackenzie', 'Robertson', 'Stewart', 'Murray', 'MacLeod', //
    'Grant', 'Ross', 'Sinclair', 'Munro', 'Cameron', 'Graham', 'Douglas', 'Henderson', 'Paterson',
  ];

  static const _longFirstNames = [
    'Maximilian Alexander Bartholomew',
    'Wilhelmina Charlotte Anastasia',
    'Bartholomewfeatherstonehaughcholmondeley',
    'Persephone Arabella Georgiana',
    'Christopherjohnathanalexander',
  ];

  static const _longLastNames = [
    'Featherstonehaugh-Cholmondeley-MacGillivray',
    'Montgomerie-Fitzwilliam of Glenfinnan and Lochaber',
    'Wolfeschlegelsteinhausenbergerdorff',
    'MacGillivray-Featherstonehaugh',
  ];

  static const _descriptions = [
    'Cracking day on the hill. Clear views all the way to Skye from the summit!',
    'Wet and windy but we made it. Soup at the top never tasted so good.',
    'First munro of the year with the club. Legs are feeling it now.',
    'Cloud inversion on the ridge, absolutely unreal.',
    'Steady walk in, boggy in places, but a great path up the final section.',
  ];

  static const _longDescriptions = [
    'What an absolutely incredible, unforgettable, once-in-a-lifetime day on the hills with the whole crew. '
        'We set off from the car park at 5am in the pitch dark, head torches on, and climbed steadily through the '
        'forest before breaking out onto the open hillside just as the sun came up over the ridge. The views from '
        'the summit stretched from the Cuillin all the way to Ben Nevis and beyond, and we sat for nearly an hour '
        'eating far too many sandwiches before tackling the long descent.\n\nFull route notes and GPX here: '
        'https://www.example.com/routes/2027/an-extremely-long-url-that-never-breaks-because-it-has-no-spaces-at-all',
    'Thiswholepostisonegiantwordwithnospaceswhatsoevertoseewhetherthelayoutcanhandletextthatcannotbewrappedonawordboundary',
  ];

  static const _comments = [
    'Brilliant photos!',
    'Well done, what a day for it.',
    'Was up there last week, the path is in great nick.',
    'Jealous!',
    'Need to get this one ticked off soon.',
  ];

  static const _longComments = [
    'This is a really long comment that keeps going and going because some people like to write an essay in the '
        'comments section about their own experience on the same hill, including the weather, the midges, what they '
        'had for lunch, and the exact time they reached every single cairn on the way up.',
    'Superlongcommentwithoutanyspacesatallsothatthetextcannotwraponawordboundaryanywhereinthewholecomment',
  ];

  static const _reviews = [
    'Great walk with a well-made path most of the way.',
    'Navigation tricky in the mist, take a compass.',
    'Stunning views from the top, worth every step.',
    'Long walk in but the ridge makes up for it.',
  ];

  static const _longReviews = [
    'An epic outing that I would recommend to anyone with a decent level of fitness and a full day to spare. The '
        'approach is long and boggy, the middle section is steep and relentless, and the final ridge is narrow and '
        'exposed in places, but the reward is one of the finest summit panoramas anywhere in the Highlands.',
  ];

  static const _listNames = ['Summer plans', 'Skye trip', 'Winter bagging', 'Cairngorm weekend', 'Easy days'];

  static const _longListNames = [
    'Summer 2027 west coast road trip with the whole extended family and the dogs',
    'Thisisaverylonglistnamewithoutanyspacesatalltobreakthelayout',
    'Munros to bag before my fortieth birthday next spring (hopefully with better weather)',
  ];

  String firstName(int i) => long ? _longFirstNames[i % _longFirstNames.length] : _firstNames[i % _firstNames.length];

  String lastName(int i) => long ? _longLastNames[i % _longLastNames.length] : _lastNames[(i * 7) % _lastNames.length];

  String description(int i) =>
      long ? _longDescriptions[i % _longDescriptions.length] : _descriptions[i % _descriptions.length];

  String comment(int i) => long ? _longComments[i % _longComments.length] : _comments[i % _comments.length];

  String review(int i) => long ? _longReviews[i % _longReviews.length] : _reviews[i % _reviews.length];

  String listName(int i) => long ? _longListNames[i % _longListNames.length] : _listNames[i % _listNames.length];

  String get currentUserFirstName => long ? 'Maximilian Alexander Bartholomew' : 'Maestro';

  String get currentUserLastName => long ? 'Featherstonehaugh-Cholmondeley-MacGillivray' : 'Tester';

  String get bio => long
      ? 'Hillwalker, photographer, amateur meteorologist and professional midge repellent tester. Working my way '
          'through all 282 munros one soggy weekend at a time, usually with a flask of tea and far too many '
          'jelly babies. Ask me about the time I got lost on the Cairngorm plateau in a whiteout!'
      : 'Munro bagger from Inverness. Always up for a hill day.';

  String achievementName(String base) => long ? '$base: the ultimate Highland completionist challenge' : base;

  String get whatsNew => long
      ? 'Classic map pins with brand new colours for completed and remaining munros;A completely redesigned '
          'profile page with photos, posts, achievements and annual challenge progress all in one place;'
          'Faster feed loading, smoother scrolling and dozens of small fixes and improvements'
      : 'Classic map pins;Faster feed loading';
}
