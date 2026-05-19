import 'package:flutter/material.dart';
import '../theme/transitions.dart';
import 'settingspage.dart';
import 'DetailPages/LunchDetailPage.dart';
import 'DetailPages/EventsDetailPage.dart';
import 'DetailPages/CampusMapDetailPage.dart';
import 'DetailPages/ReservationDetailPage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _navIndex = 0;
  late final AnimationController _anim;
  late final Animation<double> _headerFade;
  late final Animation<double> _gridFade;
  late final Animation<Offset> _gridSlide;

  static final _features = [
    _Feature(
      title: 'Lunch Menu',
      subtitle: "Today's menu",
      icon: Icons.restaurant_rounded,
      colors: [const Color(0xFFE85D04), const Color(0xFFFF9A3C)],
      page: const RunMyApp(),
    ),
    _Feature(
      title: 'Events',
      subtitle: 'Upcoming activities',
      icon: Icons.event_rounded,
      colors: [const Color(0xFF3A5BF0), const Color(0xFF6B8EFF)],
      page: const EventCreatorApp(),
    ),
    _Feature(
      title: 'Campus Map',
      subtitle: 'Buildings & rooms',
      icon: Icons.map_rounded,
      colors: [const Color(0xFF0A7A3E), const Color(0xFF2DBE6C)],
      page: const CampusMapDetailPage(),
    ),
    _Feature(
      title: 'Reservation',
      subtitle: 'Book a classroom',
      icon: Icons.calendar_month_rounded,
      colors: [const Color(0xFF6B21A8), const Color(0xFFA855F7)],
      page: const ReservationDetailPage(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _headerFade = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0, 0.5, curve: Curves.easeOut),
    );
    _gridFade = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.3, 0.9, curve: Curves.easeOut),
    );
    _gridSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
    ));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  String _formattedDate() {
    final d = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Column(
        children: [
          // ── Image header ──────────────────────────────────────────────
          SizedBox(
            height: size.height * 0.33,
            child: FadeTransition(
              opacity: _headerFade,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/photos/library.jpg',
                      fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.15),
                          Colors.black.withOpacity(0.72),
                        ],
                        stops: const [0.0, 1.0],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top row: logo + settings
                          Row(
                            children: [
                              Hero(
                                tag: 'agum_logo',
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.25),
                                        blurRadius: 8,
                                      )
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    child: Image.asset(
                                      'assets/photos/logo.jpg',
                                      width: 38,
                                      height: 38,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'AGUM',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.5,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Date + greeting
                          Text(
                            _formattedDate(),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.78),
                              fontSize: 13,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Welcome to Campus',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Feature grid ─────────────────────────────────────────────
          Expanded(
            child: SlideTransition(
              position: _gridSlide,
              child: FadeTransition(
                opacity: _gridFade,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Access',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.05,
                          ),
                          itemCount: _features.length,
                          itemBuilder: (ctx, i) =>
                              _FeatureCard(feature: _features[i]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── NavigationBar ────────────────────────────────────────────────
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) {
          if (i == 1) {
            Navigator.push(context, AppRoute.slide(const SettingsPage()));
          } else {
            setState(() => _navIndex = i);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// ── Feature card ──────────────────────────────────────────────────────────────

class _Feature {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final Widget page;
  const _Feature({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.page,
  });
}

class _FeatureCard extends StatefulWidget {
  final _Feature feature;
  const _FeatureCard({required this.feature});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 200),
      lowerBound: 0,
      upperBound: 1,
    );
    _scale = Tween<double>(begin: 1, end: 0.94).animate(
      CurvedAnimation(parent: _press, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.feature;
    return GestureDetector(
      onTapDown: (_) => _press.forward(),
      onTapUp: (_) async {
        await _press.reverse();
        if (!context.mounted) return;
        Navigator.push(context, AppRoute.fadeScale(f.page));
      },
      onTapCancel: () => _press.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: f.colors,
            ),
            boxShadow: [
              BoxShadow(
                color: f.colors.first.withOpacity(0.38),
                blurRadius: 16,
                offset: const Offset(0, 8),
                spreadRadius: -2,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(f.icon, color: Colors.white, size: 26),
                ),
                const Spacer(),
                Text(
                  f.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  f.subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.78),
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
