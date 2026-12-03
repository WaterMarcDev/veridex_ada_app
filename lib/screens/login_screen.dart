import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/scan_provider.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  final SettingsService settingsService;

  const LoginScreen({super.key, required this.settingsService});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isRegister = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    bool ok;
    if (_isRegister) {
      ok = await auth.register(
        _nameCtrl.text.trim(),
        _emailCtrl.text.trim(),
        _passwordCtrl.text,
      );
    } else {
      ok = await auth.login(
        _emailCtrl.text.trim(),
        _passwordCtrl.text,
      );
    }

    if (ok && mounted) {
      final scanProvider = context.read<ScanProvider>();
      scanProvider.checkServerHealth();
      scanProvider.loadAllScans();
    }
  }

  void _showEndpointDialog() {
    final urlCtrl = TextEditingController(text: widget.settingsService.backendUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('Backend Server URL', style: AppTheme.displaySerif(fontSize: 22)),
        content: TextField(
          controller: urlCtrl,
          style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
          decoration: const InputDecoration(
            hintText: 'https://wmttest.co.in',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              final url = urlCtrl.text.trim();
              if (url.isNotEmpty) {
                await widget.settingsService.setBackendUrl(url);
                if (mounted) {
                  context.read<ScanProvider>().updateApiBaseUrl(url);
                }
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/veridex-logo.png',
                              height: 30,
                              errorBuilder: (_, _, _) => Text(
                                'VeriDex',
                                style: AppTheme.displaySerif(fontSize: 24),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppTheme.accent.withValues(alpha: 0.35)),
                              ),
                              child: const Text(
                                'ADA',
                                style: TextStyle(
                                  color: AppTheme.accent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _isRegister ? 'Create an Account' : 'Sign in to VeriDex',
                        textAlign: TextAlign.center,
                        style: AppTheme.displaySerif(fontSize: 30),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isRegister
                            ? 'Provision your personal widget key and start auditing.'
                            : 'Access your private audit archive and widget telemetry.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textBody, fontSize: 13),
                      ),
                      const SizedBox(height: 22),

                      // Mode switch
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppTheme.bgInput,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _ModeTab(
                                label: 'Sign In',
                                active: !_isRegister,
                                onTap: () {
                                  auth.clearError();
                                  setState(() => _isRegister = false);
                                },
                              ),
                            ),
                            Expanded(
                              child: _ModeTab(
                                label: 'Create Account',
                                active: _isRegister,
                                onTap: () {
                                  auth.clearError();
                                  setState(() => _isRegister = true);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      if (_isRegister) ...[
                        TextFormField(
                          controller: _nameCtrl,
                          style: const TextStyle(color: AppTheme.textWhite, fontSize: 14),
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            hintText: 'Alex Sterling',
                            prefixIcon: Icon(Icons.person_outline, size: 18, color: AppTheme.textMuted),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 2) ? 'Enter your full name' : null,
                        ),
                        const SizedBox(height: 14),
                      ],

                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: AppTheme.textWhite, fontSize: 14),
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'alex@company.com',
                          prefixIcon: Icon(Icons.mail_outline, size: 18, color: AppTheme.textMuted),
                        ),
                        validator: (v) =>
                            (v == null || !v.contains('@')) ? 'Enter a valid email address' : null,
                      ),
                      const SizedBox(height: 14),

                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        style: const TextStyle(color: AppTheme.textWhite, fontSize: 14),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: _isRegister ? 'Minimum 8 characters' : 'Enter password',
                          prefixIcon: const Icon(Icons.lock_outline, size: 18, color: AppTheme.textMuted),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 18,
                              color: AppTheme.textMuted,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Enter your password';
                          if (_isRegister && v.length < 8) return 'Minimum 8 characters required';
                          return null;
                        },
                      ),

                      if (auth.error != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.error.withValues(alpha: 0.35)),
                          ),
                          child: Text(
                            auth.error!,
                            style: const TextStyle(color: AppTheme.error, fontSize: 12.5),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: auth.isLoading ? null : _submit,
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(_isRegister ? 'Create Account' : 'Sign In'),
                      ),
                      const SizedBox(height: 14),
                      TextButton.icon(
                        onPressed: _showEndpointDialog,
                        icon: const Icon(Icons.dns_outlined, size: 15, color: AppTheme.textMuted),
                        label: Text(
                          'Server: ${widget.settingsService.backendUrl}',
                          style: AppTheme.mono(fontSize: 11, color: AppTheme.textMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModeTab({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppTheme.bgCardHover : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: active ? Border.all(color: AppTheme.border) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppTheme.textWhite : AppTheme.textMuted,
            fontSize: 13,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
