import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const MovixaApp());

const ink = Color(0xFF101116);
const panel = Color(0xFF1B1D25);
const accent = Color(0xFFE7A84B);

class MovixaApp extends StatefulWidget {
  const MovixaApp({super.key});
  @override
  State<MovixaApp> createState() => _MovixaAppState();
}

class _MovixaAppState extends State<MovixaApp> {
  String locale = 'ar';
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Movixa',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
      useMaterial3: true,
      fontFamily: 'Arial',
    ),
    home: HomeShell(locale: locale, onLocale: (v) => setState(() => locale = v)),
  );
}

String tr(String lang, String ar, String en, String trText) =>
    lang == 'ar' ? ar : (lang == 'tr' ? trText : en);

class Drama {
  final String title, genre, description, image, video;
  final int episodes;
  const Drama(this.title, this.genre, this.description, this.image, this.video, this.episodes);
}

const dramas = <Drama>[
  Drama('آخر فرصة', 'دراما • تشويق', 'رجل يعود إلى مدينته بعد غياب طويل ليكتشف سراً يغيّر حياته.', 'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=900', 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', 42),
  Drama('ظلّ المدينة', 'جريمة • غموض', 'اختفاء غامض يقود صحفية شابة إلى شبكة أسرار خطيرة.', 'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=900', 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', 36),
  Drama('قلب من زجاج', 'رومانسي • دراما', 'قصة حب تختبرها قرارات صعبة ومسافات طويلة.', 'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=900', 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', 50),
];

class HomeShell extends StatefulWidget {
  final String locale;
  final ValueChanged<String> onLocale;
  const HomeShell({super.key, required this.locale, required this.onLocale});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final labels = [
      tr(widget.locale, 'الرئيسية', 'Home', 'Ana Sayfa'),
      tr(widget.locale, 'اكتشف', 'Discover', 'Keşfet'),
      tr(widget.locale, 'مكتبتي', 'My List', 'Listem'),
      tr(widget.locale, 'حسابي', 'Profile', 'Profil'),
    ];
    return Directionality(
      textDirection: widget.locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ink,
          title: const Text('MOVIXA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 3, color: accent)),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Language',
              onSelected: widget.onLocale,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'ar', child: Text('العربية')),
                PopupMenuItem(value: 'tr', child: Text('Türkçe')),
                PopupMenuItem(value: 'en', child: Text('English')),
              ],
              child: const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Icon(Icons.language)),
            )
          ],
        ),
        body: IndexedStack(index: tab, children: [
          HomePage(locale: widget.locale),
          DiscoverPage(locale: widget.locale),
          LibraryPage(locale: widget.locale),
          ProfilePage(locale: widget.locale),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          backgroundColor: panel,
          indicatorColor: accent.withOpacity(.2),
          destinations: [
            for (int i = 0; i < labels.length; i++)
              NavigationDestination(icon: Icon([Icons.home_outlined, Icons.explore_outlined, Icons.bookmark_outline, Icons.person_outline][i]), label: labels[i]),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String locale;
  const HomePage({super.key, required this.locale});
  @override
  Widget build(BuildContext context) {
    final featured = dramas.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text(tr(locale, 'قصص قصيرة… لحظات لا تُنسى', 'Short stories. Unforgettable moments.', 'Kısa hikâyeler. Unutulmaz anlar.'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => openDrama(context, featured, locale),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(alignment: Alignment.bottomRight, children: [
              Image.network(featured.image, height: 300, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 300, color: panel, child: const Icon(Icons.movie, size: 70))),
              Container(height: 300, decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]))),
              Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                const Chip(label: Text('MOVIXA ORIGINAL')),
                Text(featured.title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                Text(featured.genre),
                const SizedBox(height: 10),
                FilledButton.icon(onPressed: () => openDrama(context, featured, locale), icon: const Icon(Icons.play_arrow), label: Text(tr(locale, 'شاهد الآن', 'Watch now', 'Şimdi izle'))),
              ]))
            ]),
          ),
        ),
        const SizedBox(height: 26),
        SectionTitle(tr(locale, 'الأكثر مشاهدة', 'Trending now', 'Popüler')),
        const SizedBox(height: 12),
        SizedBox(height: 225, child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: dramas.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => DramaCard(drama: dramas[i], locale: locale),
        )),
        const SizedBox(height: 24),
        SectionTitle(tr(locale, 'اختر قصتك القادمة', 'Find your next story', 'Yeni hikâyeni keşfet')),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: ['دراما', 'أكشن', 'رومانسي', 'غموض'].map((x) => Chip(label: Text(x))).toList()),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold));
}

class DramaCard extends StatelessWidget {
  final Drama drama;
  final String locale;
  const DramaCard({super.key, required this.drama, required this.locale});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 145,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => openDrama(context, drama, locale),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(drama.image, height: 165, width: 145, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(height: 165, color: panel, child: const Icon(Icons.movie, size: 40)))),
        const SizedBox(height: 8),
        Text(drama.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('${drama.episodes} ${tr(locale, 'حلقة', 'episodes', 'bölüm')}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ]),
    ),
  );
}

class DiscoverPage extends StatelessWidget {
  final String locale;
  const DiscoverPage({super.key, required this.locale});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Text(tr(locale, 'اكتشف المسلسلات', 'Discover dramas', 'Dizileri keşfet'), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 16),
    for (final d in dramas) Padding(padding: const EdgeInsets.only(bottom: 14), child: DramaRow(drama: d, locale: locale)),
  ]);
}

class DramaRow extends StatelessWidget {
  final Drama drama;
  final String locale;
  const DramaRow({super.key, required this.drama, required this.locale});
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(drama.image, width: 76, height: 94, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 76, color: panel))),
    title: Text(drama.title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text('${drama.genre}\n${drama.episodes} ${tr(locale, 'حلقة', 'episodes', 'bölüm')}'),
    isThreeLine: true,
    trailing: const Icon(Icons.chevron_right),
    onTap: () => openDrama(context, drama, locale),
  );
}

class LibraryPage extends StatefulWidget {
  final String locale;
  const LibraryPage({super.key, required this.locale});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}
class _LibraryPageState extends State<LibraryPage> {
  List<String> saved = [];
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    setState(() => saved = p.getStringList('saved') ?? []);
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Text(tr(widget.locale, 'قائمتي', 'My list', 'Listem'), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    if (saved.isEmpty) Padding(padding: const EdgeInsets.only(top: 40), child: Center(child: Text(tr(widget.locale, 'لم تضف أي مسلسل بعد', 'No saved dramas yet', 'Henüz kaydedilmiş dizi yok')))),
    for (final d in dramas.where((x) => saved.contains(x.title))) DramaRow(drama: d, locale: widget.locale),
  ]);
}

class ProfilePage extends StatelessWidget {
  final String locale;
  const ProfilePage({super.key, required this.locale});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const CircleAvatar(radius: 38, backgroundColor: panel, child: Icon(Icons.person, size: 42)),
    const SizedBox(height: 14),
    const Center(child: Text('Movixa Member', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
    const SizedBox(height: 24),
    Card(color: panel, child: ListTile(leading: const Icon(Icons.monetization_on, color: accent), title: Text(tr(locale, 'رصيد العملات', 'Coin balance', 'Jeton bakiyesi')), subtitle: const Text('0'))),
    Card(color: panel, child: ListTile(leading: const Icon(Icons.workspace_premium), title: Text(tr(locale, 'الاشتراك المميز', 'Premium membership', 'Premium üyelik')), subtitle: Text(tr(locale, 'قريباً', 'Coming soon', 'Yakında')))),
    Card(color: panel, child: ListTile(leading: const Icon(Icons.help_outline), title: Text(tr(locale, 'المساعدة والدعم', 'Help & support', 'Yardım ve destek')))),
    const Padding(padding: EdgeInsets.only(top: 18), child: Text('MOVIXA • Version 0.1.0', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38))),
  ]);
}

Future<void> openDrama(BuildContext context, Drama drama, String locale) async {
  await Navigator.push(context, MaterialPageRoute(builder: (_) => DramaDetails(drama: drama, locale: locale)));
}

class DramaDetails extends StatefulWidget {
  final Drama drama;
  final String locale;
  const DramaDetails({super.key, required this.drama, required this.locale});
  @override
  State<DramaDetails> createState() => _DramaDetailsState();
}
class _DramaDetailsState extends State<DramaDetails> {
  bool saved = false;
  @override
  void initState() { super.initState(); checkSaved(); }
  Future<void> checkSaved() async {
    final p = await SharedPreferences.getInstance();
    setState(() => saved = (p.getStringList('saved') ?? []).contains(widget.drama.title));
  }
  Future<void> toggleSaved() async {
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList('saved') ?? [];
    saved ? list.remove(widget.drama.title) : list.add(widget.drama.title);
    await p.setStringList('saved', list);
    setState(() => saved = !saved);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.drama.title), actions: [IconButton(onPressed: toggleSaved, icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border))]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(widget.drama.image, height: 230, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 230, color: panel))),
      const SizedBox(height: 18),
      Text(widget.drama.title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
      Text(widget.drama.genre, style: const TextStyle(color: accent)),
      const SizedBox(height: 10),
      Text(widget.drama.description),
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPage(url: widget.drama.video))), icon: const Icon(Icons.play_arrow), label: Text(tr(widget.locale, 'تشغيل الحلقة الأولى', 'Play episode 1', '1. bölümü oynat'))),
      const SizedBox(height: 18),
      SectionTitle(tr(widget.locale, 'الحلقات', 'Episodes', 'Bölümler')),
      for (int i = 1; i <= 8; i++)
        ListTile(
          leading: CircleAvatar(backgroundColor: panel, child: Text('$i')),
          title: Text('${tr(widget.locale, 'الحلقة', 'Episode', 'Bölüm')} $i'),
          subtitle: Text(i <= 3 ? tr(widget.locale, 'مجانية', 'Free', 'Ücretsiz') : tr(widget.locale, 'تُفتح بالعملات — قريباً', 'Coin unlock — coming soon', 'Jetonla açılır — yakında')),
          trailing: Icon(i <= 3 ? Icons.play_circle_outline : Icons.lock_outline, color: i <= 3 ? accent : Colors.white54),
          onTap: i <= 3 ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPage(url: widget.drama.video))) : () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(widget.locale, 'نظام الدفع سيُضاف بعد ربط بوابة الدفع', 'Payments will be enabled after payment integration', 'Ödeme entegrasyonu daha sonra eklenecek')))),
        )
    ]),
  );
}

class VideoPage extends StatefulWidget {
  final String url;
  const VideoPage({super.key, required this.url});
  @override
  State<VideoPage> createState() => _VideoPageState();
}
class _VideoPageState extends State<VideoPage> {
  late VideoPlayerController controller;
  bool ready = false;
  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) { if (mounted) setState(() => ready = true); controller.play(); });
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(backgroundColor: Colors.black, title: const Text('MOVIXA')),
    body: Center(child: ready
      ? AspectRatio(aspectRatio: controller.value.aspectRatio, child: Stack(alignment: Alignment.bottomCenter, children: [
          VideoPlayer(controller),
          VideoProgressIndicator(controller, allowScrubbing: true),
          Center(child: IconButton(iconSize: 64, onPressed: () => setState(() => controller.value.isPlaying ? controller.pause() : controller.play()), icon: Icon(controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle, color: Colors.white))),
        ]))
      : const CircularProgressIndicator()),
  );
}
