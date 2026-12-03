// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../painters/direction_painter.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'design_gallery_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final error = AppScope.read(context).signIn(_name.text);
    setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    // Short screens, or the keyboard being open, get a compact layout so the
    // Continue button stays visible.
    final available = MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final compact = available < 640;
    return Scaffold(
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: EdgeInsets.fromLTRB(24, compact ? 16 : 48, 24, 24),
            children: [
              Center(
                child: CustomPaint(
                  size: Size.square(compact ? 56 : 110),
                  painter:
                      const DirectionPainter(AppColors.sage, angleRad: 0.5),
                ),
              ),
              SizedBox(height: compact ? 10 : 28),
              Text(
                'Party, Find Me',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 26 : 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.outline,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Find your friends in the crowd.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.sageDark),
              ),
              SizedBox(height: compact ? 18 : 40),
              TextField(
                key: const Key('nameField'),
                controller: _name,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Your name',
                  hintText: 'What should friends call you?',
                  errorText: _error,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('continueButton'),
                onPressed: _submit,
                child: const Text('Continue'),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DesignGalleryScreen(),
                  ),
                ),
                child: const Text('View design concepts'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
