import 'package:flutter/material.dart';

import 'common.dart';
import 'shell.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'TOEIC Reading',
    theme: buildTheme(),
    home: const LoginScreen(),
  ));
}

const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF64748B);
const _body = Color(0xFF475569);
const _line = Color(0xFFE2E8F0);
const _soft = Color(0xFFF1F5F9);

/// Màn hình Profile theo mẫu Figma. Khung rộng 390, padding ngang 24 (nội dung 342).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 390,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. TopBar
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SquareButton(icon: Icons.arrow_back_ios_new),
                      Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _ink,
                        ),
                      ),
                      _SquareButton(icon: Icons.share),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2. Profile Header
                  const Column(
                    children: [
                      _Avatar(),
                      SizedBox(height: 16),
                      Text(
                        'Alex Rivers',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Lead Mobile Engineer',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: _muted,
                        ),
                      ),
                      SizedBox(height: 10),
                      _LocationPill(text: 'Tokyo, Japan'),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 3. Stats Card
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: _cardDecoration(
                      radius: 20,
                      shadow: const BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Expanded(child: _Stat(value: '148', label: 'Projects')),
                        VerticalDivider(width: 1, thickness: 1, indent: 0, endIndent: 0, color: _line),
                        Expanded(child: _Stat(value: '9 Yrs', label: 'Experience')),
                        VerticalDivider(width: 1, thickness: 1, indent: 0, endIndent: 0, color: _line),
                        Expanded(child: _Stat(value: '4.9', label: 'Rating')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 4. About Me
                  const _SectionTitle('About Me'),
                  const SizedBox(height: 8),
                  const Text(
                    'Passionate Lead Mobile Engineer specialized in Flutter, Dart, '
                    'and building high-performance cross-platform applications. '
                    'Focused on elegant architecture, intuitive UX, and design systems.',
                    style: TextStyle(fontSize: 14, height: 21 / 14, color: _body),
                  ),
                  const SizedBox(height: 24),

                  // 5. Skills & Expertise
                  const _SectionTitle('Skills & Expertise'),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _SkillChip(
                        label: 'Flutter',
                        icon: Icons.flutter_dash,
                        bg: Color(0xFFE0F2FE),
                        fg: Color(0xFF0369A1),
                      ),
                      _SkillChip(
                        label: 'Dart',
                        icon: Icons.code,
                        bg: Color(0xFFDCFCE7),
                        fg: Color(0xFF15803D),
                      ),
                      _SkillChip(
                        label: 'Clean Arch',
                        icon: Icons.layers,
                        bg: Color(0xFFFEE2E2),
                        fg: Color(0xFFB91C1C),
                      ),
                      _SkillChip(
                        label: 'UI/UX',
                        icon: Icons.design_services,
                        bg: Color(0xFFF3E8FF),
                        fg: Color(0xFF7E22CE),
                      ),
                      _SkillChip(
                        label: 'Firebase',
                        icon: Icons.local_fire_department,
                        bg: Color(0xFFFFEDD5),
                        fg: Color(0xFFC2410C),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 6. Featured Projects
                  const _SectionTitle('Featured Projects'),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Expanded(
                        child: _ProjectCard(
                          title: 'E-Shop Flutter',
                          subtitle: 'Mobile App • 2026',
                          image: 'images/kiemtra/e_shop.png',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _ProjectCard(
                          title: 'Crypto Vault',
                          subtitle: 'Finance • Clean Arch',
                          image: 'images/kiemtra/crypto_vault.png',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 7. Contact Card
                  Container(
                    decoration: _cardDecoration(
                      radius: 20,
                      shadow: const BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ),
                    child: const Column(
                      children: [
                        _ContactRow(
                          icon: Icons.alternate_email,
                          text: 'Contact Information',
                          bold: true,
                        ),
                        Divider(height: 1, thickness: 1, color: _soft),
                        _ContactRow(
                          icon: Icons.email,
                          text: 'alex.rivers@email.com',
                        ),
                        Divider(height: 1, thickness: 1, color: _soft),
                        _ContactRow(
                          icon: Icons.phone,
                          text: '+81 (90) 1234-5678',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration({required double radius, BoxShadow? shadow}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: shadow == null ? null : [shadow],
  );
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Icon(icon, color: _ink, size: 22),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        children: [
          // Vòng viền 3px
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _line,
            ),
            padding: const EdgeInsets.all(3),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF9CA3AF), Color(0xFF374151)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'images/kiemtra/avatar.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Badge xác minh 32px
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.check, size: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationPill extends StatelessWidget {
  const _LocationPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, size: 14, color: _body),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _body,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: _muted),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: _ink,
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.title,
    required this.subtitle,
    required this.image,
  });

  final String title;
  final String subtitle;
  final String image;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 165,
      height: 145,
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(
        radius: 16,
        shadow: const BoxShadow(
          color: Color(0x14000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            image,
            width: 165,
            height: 85,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: _muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.text,
    this.bold = false,
  });

  final IconData icon;
  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _soft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: _ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                color: _ink,
              ),
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: _muted),
        ],
      ),
    );
  }
}
