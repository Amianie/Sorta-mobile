import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../core/sorta_theme.dart';
import '../models/sorta_models.dart';
import '../services/plastic_classifier.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/chat_view_model.dart';
import '../view_models/explore_view_model.dart';
import '../view_models/scan_view_model.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.onContinue,
    required this.authViewModel,
  });
  final void Function(String, String, AccountType) onContinue;
  final AuthViewModel authViewModel;
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _agency = TextEditingController();
  final _form = GlobalKey<FormState>();

  bool get _register => widget.authViewModel.isRegistering;
  AccountType get _type => widget.authViewModel.accountType;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _agency.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: mint,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: forest,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    _register
                        ? 'Create your\nSorta account'
                        : 'A cleaner future,\none scan at a time',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _register
                        ? 'Join your local circular community.'
                        : 'Sort plastic. Earn tokens. Connect with recyclers.',
                    style: const TextStyle(color: muted, fontSize: 15),
                  ),
                  const SizedBox(height: 28),
                  if (_register) ...[
                    const Text(
                      'I am joining as',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _RoleChoice(
                            label: 'Community member',
                            icon: Icons.person_outline,
                            selected: _type == AccountType.member,
                            onTap: () => setState(
                              () => widget.authViewModel.selectAccountType(
                                AccountType.member,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _RoleChoice(
                            label: 'Recycling agency',
                            icon: Icons.recycling_rounded,
                            selected: _type == AccountType.recycler,
                            onTap: () => setState(
                              () => widget.authViewModel.selectAccountType(
                                AccountType.recycler,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    _Field(
                      controller: _name,
                      label: _type == AccountType.recycler
                          ? 'Contact person'
                          : 'Full name',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 12),
                    if (_type == AccountType.recycler) ...[
                      _Field(
                        controller: _agency,
                        label: 'Agency name',
                        icon: Icons.business_outlined,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                  _Field(
                    controller: _email,
                    label: 'Email address',
                    icon: Icons.mail_outline,
                    keyboard: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    controller: _password,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscure: true,
                  ),
                  const SizedBox(height: 19),
                  ElevatedButton(
                    onPressed: () {
                      if (_form.currentState!.validate())
                        widget.onContinue(
                          widget.authViewModel.resolveDisplayName(
                            fullName: _name.text,
                            email: _email.text.trim(),
                            agencyName: _agency.text,
                          ),
                          _email.text.trim(),
                          _type,
                        );
                    },
                    child: Text(_register ? 'Create account' : 'Sign in'),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          setState(widget.authViewModel.toggleRegistration),
                      child: Text(
                        _register
                            ? 'Already have an account? Sign in'
                            : 'New to Sorta? Create an account',
                        style: const TextStyle(
                          color: forest,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (!_register) ...[
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        'Demo: enter any email and password to continue.',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'MADE FOR CIRCULAR COMMUNITIES',
                          style: TextStyle(
                            color: muted,
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _RoleChoice extends StatelessWidget {
  const _RoleChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? mint : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? forest : const Color(0xFFE7ECE8),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: forest),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.keyboard,
  });
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboard;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    obscureText: obscure,
    keyboardType: keyboard,
    validator: (v) => (v == null || v.trim().isEmpty)
        ? 'Please enter $label'.toLowerCase()
        : null,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: muted),
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.name,
    required this.email,
    required this.type,
    required this.tokens,
    required this.scans,
    required this.posts,
    required this.chats,
    required this.onScan,
    required this.onPost,
    required this.onChat,
    required this.onVerify,
    required this.onSendMessage,
    required this.onSignOut,
  });
  final String name, email;
  final AccountType type;
  final int tokens;
  final List<ScanLog> scans;
  final List<WastePost> posts;
  final List<ChatThread> chats;
  final void Function(ScanResult) onScan;
  final void Function(WastePost) onPost;
  final void Function(String) onChat;
  final void Function(WastePost) onVerify;
  final void Function(ChatThread, String) onSendMessage;
  final VoidCallback onSignOut;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  void _launchScan() async {
    final result = await Navigator.push<ScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
    if (result != null && mounted) {
      widget.onScan(result);
      final summary = result.detections
          .map((d) => '${d.material} ${d.object} x${d.count}')
          .join(', ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('+1 token · $summary added to your sort history'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recycler = widget.type == AccountType.recycler;
    final pages = <Widget>[
      recycler
          ? RecyclerHome(
              name: widget.name,
              posts: widget.posts,
              onExplore: () => setState(() => _tab = 1),
              onChat: widget.onChat,
              onVerify: widget.onVerify,
            )
          : MemberHome(
              name: widget.name,
              tokens: widget.tokens,
              scans: widget.scans,
              onScan: _launchScan,
              onList: _showListDialog,
            ),
      ExploreScreen(
        recycler: recycler,
        posts: widget.posts,
        onChat: widget.onChat,
        onList: _showListDialog,
        onVerify: widget.onVerify,
      ),
      MessagesScreen(
        chats: widget.chats,
        onChanged: () => setState(() {}),
        onSendMessage: widget.onSendMessage,
      ),
      ProfileScreen(
        name: widget.name,
        email: widget.email,
        type: widget.type,
        tokens: widget.tokens,
        scans: widget.scans.fold<int>(0, (sum, scan) => sum + scan.count),
        onSignOut: widget.onSignOut,
      ),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: recycler ? () => setState(() => _tab = 1) : _launchScan,
        backgroundColor: forest,
        foregroundColor: Colors.white,
        icon: Icon(recycler ? Icons.search_rounded : Icons.camera_alt_rounded),
        label: Text(
          recycler ? 'Find plastics' : 'Scan plastic',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        indicatorColor: mint,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(
              recycler ? Icons.people_outline : Icons.storefront_outlined,
            ),
            selectedIcon: Icon(recycler ? Icons.people : Icons.storefront),
            label: recycler ? 'Community' : 'Agencies',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _showListDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => _ListWasteSheet(
        name: widget.name,
        onPost: (post) {
          widget.onPost(post);
          setState(() {});
        },
      ),
    );
  }
}

class MemberHome extends StatelessWidget {
  const MemberHome({
    super.key,
    required this.name,
    required this.tokens,
    required this.scans,
    required this.onScan,
    required this.onList,
  });
  final String name;
  final int tokens;
  final List<ScanLog> scans;
  final VoidCallback onScan, onList;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
        children: [
          _TopBar(name: name, subtitle: 'Your small actions add up.'),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D674C), Color(0xFF238461)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR SORTA TOKENS',
                  style: TextStyle(
                    color: Color(0xFFD4F0E4),
                    fontSize: 11,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$tokens',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 46,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 5, left: 8),
                      child: Text(
                        'tokens earned',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _WhiteButton(
                        icon: Icons.camera_alt_outlined,
                        label: 'Scan an item',
                        onTap: onScan,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _WhiteButton(
                        icon: Icons.local_shipping_outlined,
                        label: 'Request pickup',
                        onTap: onList,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          const _SectionTitle('Your impact', trailing: 'This month'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  value: '${scans.fold<int>(0, (sum, s) => sum + s.count)}',
                  label: 'Items sorted',
                  icon: Icons.recycling_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  value: '${_countMaterial(scans, 'PET')}',
                  label: 'PET bottles',
                  icon: Icons.local_drink_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  value: '${_countMaterial(scans, 'HDPE')}',
                  label: 'HDPE items',
                  icon: Icons.water_drop_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 23),
          const _SectionTitle('Recent scans', trailing: 'View all'),
          const SizedBox(height: 8),
          if (scans.isEmpty)
            const _EmptyCard(
              icon: Icons.qr_code_scanner,
              title: 'Your scan history starts here',
              subtitle: 'Scan a clean plastic item and it will appear here.',
            )
          else
            ...scans.take(4).map((s) => _ScanRow(scan: s)),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5DF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: Color(0xFFAA7412)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sorting tip',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Rinse containers and remove leftover food before recycling.',
                        style: TextStyle(color: muted, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

int _countMaterial(List<ScanLog> scans, String material) => scans
    .where((s) => s.material == material)
    .fold(0, (sum, s) => sum + s.count);

class RecyclerHome extends StatelessWidget {
  const RecyclerHome({
    super.key,
    required this.name,
    required this.posts,
    required this.onExplore,
    required this.onChat,
    required this.onVerify,
  });
  final String name;
  final List<WastePost> posts;
  final VoidCallback onExplore;
  final void Function(String) onChat;
  final void Function(WastePost) onVerify;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          _TopBar(name: name, subtitle: 'Grow your community impact.'),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF183D32),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.recycling, color: Color(0xFF9DE2C4), size: 28),
                const SizedBox(height: 12),
                const Text(
                  'Local plastics,\nready for a new life.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Connect with people sorting waste near you.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 17),
                FilledButton.tonalIcon(
                  onPressed: onExplore,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Browse community'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: forest,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionTitle('Community snapshot'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  value: '${posts.length}',
                  label: 'Available lots',
                  icon: Icons.inventory_2_outlined,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: _MetricCard(
                  value: '3',
                  label: 'Plastic types',
                  icon: Icons.category_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 23),
          const _SectionTitle('Recently listed'),
          const SizedBox(height: 8),
          ...posts
              .take(3)
              .map(
                (p) => _PostCard(
                  post: p,
                  recycler: true,
                  onTap: () => _showPostDetails(
                    context,
                    p,
                    onChat,
                    recycler: true,
                    onVerify: () => onVerify(p),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.recycler,
    required this.posts,
    required this.onChat,
    required this.onList,
    required this.onVerify,
  });
  final bool recycler;
  final List<WastePost> posts;
  final void Function(String) onChat;
  final VoidCallback onList;
  final void Function(WastePost) onVerify;
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _viewModel = ExploreViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.posts.where(_viewModel.matchesPost).toList();
    final agencies =
        const [
              (
                'GreenLoop Recycling',
                'PET · HDPE · PP',
                'Kilimani, Nairobi',
                'Verified partner',
              ),
              (
                'TakaCycle Hub',
                'PET bottles · Containers',
                'Westlands, Nairobi',
                'Daily collections',
              ),
              (
                'EcoMtaa Collectors',
                'HDPE · PP · Other',
                'Lavington, Nairobi',
                'Community recycler',
              ),
            ]
            .where(
              (agency) => _viewModel.matchesAgency(
                '${agency.$1} ${agency.$2} ${agency.$3} ${agency.$4}',
              ),
            )
            .toList();
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.recycler ? 'People near you' : 'Find a recycler',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.recycler
                      ? 'Browse sorted plastics and arrange a collection.'
                      : 'Connect with a local recycling partner.',
                  style: const TextStyle(color: muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (s) => setState(() => _viewModel.setQuery(s)),
                  decoration: InputDecoration(
                    hintText: widget.recycler
                        ? 'Search by material or area'
                        : 'Search recycling agencies',
                    prefixIcon: const Icon(Icons.search, color: muted),
                    suffixIcon: IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.tune, color: muted),
                    ),
                  ),
                ),
                if (widget.recycler) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ExploreViewModel.filters
                          .map(
                            (f) => Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: ChoiceChip(
                                label: Text(f),
                                selected: _viewModel.filter == f,
                                onSelected: (_) =>
                                    setState(() => _viewModel.setFilter(f)),
                                selectedColor: mint,
                                labelStyle: TextStyle(
                                  color: _viewModel.filter == f ? forest : ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: widget.recycler
                ? shown.isEmpty
                      ? const Center(
                          child: Text(
                            'No plastic lots match this search.',
                            style: TextStyle(color: muted),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 3, 20, 108),
                          children: [
                            Text(
                              '${shown.length} listings · Nairobi',
                              style: const TextStyle(
                                color: muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...shown.map(
                              (p) => _PostCard(
                                post: p,
                                recycler: true,
                                onTap: () => _showPostDetails(
                                  context,
                                  p,
                                  widget.onChat,
                                  recycler: true,
                                  onVerify: () => widget.onVerify(p),
                                ),
                              ),
                            ),
                          ],
                        )
                : agencies.isEmpty
                ? const Center(
                    child: Text(
                      'No agencies match this search.',
                      style: TextStyle(color: muted),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 3, 20, 108),
                    children: [
                      Text(
                        '${agencies.length} local partners',
                        style: const TextStyle(
                          color: muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...agencies.map(
                        (a) => _AgencyCard(
                          name: a.$1,
                          materials: a.$2,
                          area: a.$3,
                          detail: a.$4,
                          onTap: () {
                            widget.onChat(a.$1);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Conversation with ${a.$1} is ready in Messages.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.recycler,
    required this.onTap,
  });
  final WastePost post;
  final bool recycler;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 11),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE9EEEA)),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: mint,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(_materialIcon(post.material), color: forest),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${post.count} ${post.material} items',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${post.name} · ${post.location}',
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6EC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    post.status,
                    style: const TextStyle(
                      color: forest,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, color: muted, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    post.location,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ),
                Text(
                  recycler ? 'View details  ›' : 'Contact agency  ›',
                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

IconData _materialIcon(String material) => material == 'PET'
    ? Icons.local_drink_outlined
    : material == 'HDPE'
    ? Icons.cleaning_services_outlined
    : Icons.recycling_rounded;

void _showPostDetails(
  BuildContext context,
  WastePost post,
  void Function(String) onChat, {
  required bool recycler,
  VoidCallback? onVerify,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE4DF),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            '${post.count} ${post.material} items',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '${post.name} has sorted ${post.material} plastic for collection.',
            style: const TextStyle(color: muted),
          ),
          const SizedBox(height: 18),
          _DetailLine(
            icon: Icons.location_on_outlined,
            title: 'Pickup area',
            value: post.location,
          ),
          _DetailLine(
            icon: Icons.verified_outlined,
            title: 'Sorting status',
            value: post.status == 'Verified'
                ? 'Verified by recycling partner'
                : 'User-confirmed · ready for verification',
          ),
          const SizedBox(height: 12),
          if (recycler && post.status != 'Verified')
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton.icon(
                onPressed: () {
                  onVerify?.call();
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Plastic listing marked as verified.'),
                    ),
                  );
                },
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Verify this listing'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: forest,
                ),
              ),
            ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              onChat(post.name);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Conversation with ${post.name} is ready in Messages.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Message about collection'),
          ),
        ],
      ),
    ),
  );
}

class _AgencyCard extends StatelessWidget {
  const _AgencyCard({
    required this.name,
    required this.materials,
    required this.area,
    required this.detail,
    required this.onTap,
  });
  final String name, materials, area, detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 11),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE9EEEA)),
    ),
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.all(14),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.recycling_rounded, color: forest),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          '$materials\n$area · $detail',
          style: const TextStyle(color: muted, height: 1.5),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: forest),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(icon, color: forest),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(value, style: const TextStyle(color: muted, fontSize: 13)),
            ],
          ),
        ),
      ],
    ),
  );
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({
    super.key,
    required this.chats,
    required this.onChanged,
    required this.onSendMessage,
  });
  final List<ChatThread> chats;
  final VoidCallback onChanged;
  final void Function(ChatThread, String) onSendMessage;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Messages',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Coordinate collections and share updates.',
                  style: TextStyle(color: muted),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: chats.isEmpty
              ? const Center(
                  child: Text(
                    'Your conversations will appear here.',
                    style: TextStyle(color: muted),
                  ),
                )
              : ListView.separated(
                  itemCount: chats.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 82),
                  itemBuilder: (context, i) {
                    final c = chats[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 7,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: mint,
                        foregroundColor: forest,
                        child: Text(
                          c.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      title: Text(
                        c.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        c.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            c.time,
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                          if (c.unread > 0)
                            Container(
                              margin: const EdgeInsets.only(top: 5),
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: forest,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chat: c,
                              onSendMessage: onSendMessage,
                            ),
                          ),
                        );
                        onChanged();
                      },
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.chat,
    required this.onSendMessage,
  });
  final ChatThread chat;
  final void Function(ChatThread, String) onSendMessage;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  late final ChatViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChatViewModel(
      chat: widget.chat,
      onSendMessage: widget.onSendMessage,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(widget.chat.name),
        leading: const BackButton(),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            color: mint,
            child: const Text(
              'Keep pickup details and location updates in this conversation.',
              textAlign: TextAlign.center,
              style: TextStyle(color: forest, fontSize: 12),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _Bubble(text: _viewModel.initialMessage, mine: false),
                ),
                ..._viewModel.messages.map(
                  (s) => Align(
                    alignment: Alignment.centerRight,
                    child: _Bubble(text: s, mine: true),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Write a message',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: forest,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  void _send() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      _viewModel.send(text);
      _controller.clear();
    }
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});
  final String text;
  final bool mine;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(13),
    constraints: const BoxConstraints(maxWidth: 290),
    decoration: BoxDecoration(
      color: mine ? forest : Colors.white,
      borderRadius: BorderRadius.only(
        topLeft: const Radius.circular(16),
        topRight: const Radius.circular(16),
        bottomLeft: Radius.circular(mine ? 16 : 4),
        bottomRight: Radius.circular(mine ? 4 : 16),
      ),
    ),
    child: Text(text, style: TextStyle(color: mine ? Colors.white : ink)),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.type,
    required this.tokens,
    required this.scans,
    required this.onSignOut,
  });
  final String name, email;
  final AccountType type;
  final int tokens, scans;
  final VoidCallback onSignOut;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        Text('Your profile', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 19),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 29,
                backgroundColor: mint,
                foregroundColor: forest,
                child: Icon(Icons.person, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    Text(email, style: const TextStyle(color: muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _ProfileTile(
          icon: type == AccountType.recycler
              ? Icons.recycling
              : Icons.eco_outlined,
          title: type == AccountType.recycler
              ? 'Recycling agency'
              : 'Community member',
          subtitle: type == AccountType.recycler
              ? 'Registered partner'
              : 'Sort. Earn. Repeat.',
        ),
        _ProfileTile(
          icon: Icons.stars_outlined,
          title: '$tokens Sorta tokens',
          subtitle: 'Earn one token for each scan',
        ),
        _ProfileTile(
          icon: Icons.history,
          title: '$scans items scanned',
          subtitle: 'Your sorting activity',
        ),
        _ProfileTile(
          icon: Icons.shield_outlined,
          title: 'Account & privacy',
          subtitle: 'Manage your information',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            minimumSize: const Size.fromHeight(50),
            side: const BorderSide(color: Color(0xFFDDE5DF)),
          ),
        ),
      ],
    ),
  );
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: forest),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: const TextStyle(color: muted)),
      trailing: const Icon(Icons.chevron_right, color: muted),
    ),
  );
}

class _ListWasteSheet extends StatefulWidget {
  const _ListWasteSheet({required this.name, required this.onPost});
  final String name;
  final void Function(WastePost) onPost;
  @override
  State<_ListWasteSheet> createState() => _ListWasteSheetState();
}

class _ListWasteSheetState extends State<_ListWasteSheet> {
  String _material = 'PET';
  final _count = TextEditingController(text: '1');
  final _location = TextEditingController();
  @override
  void dispose() {
    _count.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      22,
      22,
      22,
      MediaQuery.of(context).viewInsets.bottom + 24,
    ),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Arrange a pickup',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text(
            'Let nearby recycling partners know what you have.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 18),
          const Text(
            'Plastic type',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            children: ['PET', 'HDPE', 'PP', 'Other']
                .map(
                  (m) => ChoiceChip(
                    label: Text(m),
                    selected: _material == m,
                    onSelected: (_) => setState(() => _material = m),
                    selectedColor: mint,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _count,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Number of items',
              prefixIcon: Icon(Icons.inventory_2_outlined),
            ),
          ),
          const SizedBox(height: 11),
          TextField(
            controller: _location,
            decoration: const InputDecoration(
              labelText: 'Pickup area or location',
              hintText: 'e.g. Kilimani, Nairobi',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 17),
          ElevatedButton(
            onPressed: () {
              final count = int.tryParse(_count.text) ?? 0;
              if (count < 1 || _location.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Add an item count and pickup location.'),
                  ),
                );
                return;
              }
              widget.onPost(
                WastePost(
                  name: widget.name,
                  material: _material,
                  count: count,
                  location: _location.text.trim(),
                  owner: widget.name,
                ),
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Your plastics are visible to recycling partners.',
                  ),
                ),
              );
            },
            child: const Text('Share with recyclers'),
          ),
        ],
      ),
    ),
  );
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final ScanViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ScanViewModel(classifier: DemoPlasticClassifier());
    _viewModel.initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  String _summary(ScanResult result) => result.detections
      .map(
        (detection) =>
            '${detection.material} ${detection.object} x${detection.count}',
      )
      .join(' · ');

  int _itemCount(ScanResult result) =>
      result.detections.fold(0, (sum, detection) => sum + detection.count);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) {
      final result = _viewModel.result;
      return Scaffold(
        backgroundColor: const Color(0xFF10251E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF10251E),
          foregroundColor: Colors.white,
          title: const Text(
            'Scan plastic',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _viewModel.isCameraReady
                            ? CameraPreview(_viewModel.camera!)
                            : Container(
                                color: const Color(0xFF20382E),
                                child: Center(
                                  child: _viewModel.isLoading
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                      : const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 60,
                                          color: Colors.white38,
                                        ),
                                ),
                              ),
                        if (_viewModel.isCameraReady) const _CameraGuide(),
                        if (result != null)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              margin: const EdgeInsets.all(14),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(17),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: forest),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _summary(result),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                            color: ink,
                                          ),
                                        ),
                                        Text(
                                          'Demo result · ${_itemCount(result)} item${_itemCount(result) == 1 ? '' : 's'} identified',
                                          style: const TextStyle(
                                            color: muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Text(
                                    '+1 token',
                                    style: TextStyle(
                                      color: forest,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Flexible(
                flex: 2,
                fit: FlexFit.loose,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 23),
                  child: Column(
                    children: [
                      if (_viewModel.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _viewModel.error!,
                            style: const TextStyle(color: Color(0xFFFFC2B8)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      Text(
                        result == null
                            ? 'Center plastic items in the frame'
                            : 'Review the detected type and count before saving.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed:
                              _viewModel.isLoading ||
                                  _viewModel.isCapturing ||
                                  !_viewModel.isCameraReady
                              ? null
                              : result == null
                              ? _viewModel.capture
                              : () => Navigator.pop(
                                  context,
                                  _viewModel.confirmResult(),
                                ),
                          icon: Icon(
                            result == null ? Icons.camera : Icons.check,
                          ),
                          label: Text(
                            _viewModel.isCapturing
                                ? 'Identifying...'
                                : result == null
                                ? 'Capture & identify'
                                : 'Confirm scan',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF8CE1B8),
                            foregroundColor: const Color(0xFF123B2C),
                            minimumSize: const Size.fromHeight(54),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _CameraGuide extends StatelessWidget {
  const _CameraGuide();
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 240,
      height: 300,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white70, width: 1.5),
        borderRadius: BorderRadius.circular(28),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.name, required this.subtitle});
  final String name, subtitle;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, $name 👋',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: muted)),
          ],
        ),
      ),
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.eco_rounded, color: forest),
      ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});
  final String title;
  final String? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
      ),
      if (trailing != null)
        Text(trailing!, style: const TextStyle(color: muted, fontSize: 12)),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
    required this.icon,
  });
  final String value, label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: forest, size: 20),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: muted, fontSize: 10),
        ),
      ],
    ),
  );
}

class _WhiteButton extends StatelessWidget {
  const _WhiteButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(13),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: forest),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: forest,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ScanRow extends StatelessWidget {
  const _ScanRow({required this.scan});
  final ScanLog scan;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 2),
    leading: Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(_materialIcon(scan.material), color: forest),
    ),
    title: Text(
      '${scan.material} ${scan.object}',
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
    subtitle: Text(
      '${scan.time.hour.toString().padLeft(2, '0')}:${scan.time.minute.toString().padLeft(2, '0')} · ${scan.count} item${scan.count == 1 ? '' : 's'}',
    ),
    trailing: const Text(
      '+1 token',
      style: TextStyle(color: forest, fontWeight: FontWeight.w700),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Row(
      children: [
        Icon(icon, color: forest, size: 27),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                subtitle,
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
