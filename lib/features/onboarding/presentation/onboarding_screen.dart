import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../services/local_storage_service.dart';
import '../../auth/presentation/auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  bool _isLastPage = false;

  final _pages = const [
    _OnboardingPage(
      icon: Icons.task_alt,
      title: 'Smart Task Management',
      description:
          'Create, organize, and track your tasks with intelligent '
          'categorization and priority management.',
      color: Color(0xFF6C63FF),
    ),
    _OnboardingPage(
      icon: Icons.mic,
      title: 'Voice AI Input',
      description:
          'Simply speak your tasks and let AI parse them into '
          'structured entries with dates, times, and priorities.',
      color: Color(0xFF00BCD4),
    ),
    _OnboardingPage(
      icon: Icons.chat_bubble_outline,
      title: 'AI Chat Assistant',
      description:
          'Chat with your AI assistant to plan your day, get '
          'productivity tips, and manage your schedule.',
      color: Color(0xFF4CAF50),
    ),
    _OnboardingPage(
      icon: Icons.emoji_events,
      title: 'Gamification & Streaks',
      description:
          'Stay motivated with daily streaks, points, and '
          'productivity scores. Level up as you complete tasks!',
      color: Color(0xFFFF9800),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _completeOnboarding() {
    LocalStorageService.setOnboardingComplete();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _completeOnboarding,
                child: const Text('Skip'),
              ),
            ),

            // Pages
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) {
                  setState(() => _isLastPage = index == _pages.length - 1);
                },
                children: _pages,
              ),
            ),

            // Indicator + button
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SmoothPageIndicator(
                    controller: _controller,
                    count: _pages.length,
                    effect: WormEffect(
                      dotHeight: 10,
                      dotWidth: 10,
                      activeDotColor: theme.colorScheme.primary,
                      dotColor: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _isLastPage
                        ? _completeOnboarding
                        : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            ),
                    icon: Icon(
                      _isLastPage ? Icons.check : Icons.arrow_forward,
                    ),
                    label: Text(_isLastPage ? 'Get Started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 60, color: color),
          ),
          const SizedBox(height: 40),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
