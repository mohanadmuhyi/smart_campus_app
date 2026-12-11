import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_service.dart';

class AuthScreen extends StatefulWidget {
  final ValueChanged<bool> onRegistering;

  const AuthScreen({
    super.key,
    required this.onRegistering,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool register = false;
  bool busy = false;
  bool hidden = true;

  String error = '';

  Future<void> submit() async {
    if (email.text.trim().isEmpty ||
        password.text.isEmpty ||
        (register && name.text.trim().isEmpty)) {
      setState(() {
        error = 'Please fill in all fields.';
      });
      return;
    }

    setState(() {
      busy = true;
      error = '';
    });

    try {
      if (register) {
        widget.onRegistering(true);

        final fullName = name.text.trim();

        final result = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );

        try {
          await ProfileService.createIfMissing(
            result.user!,
            fullName,
          );
        } catch (_) {
          await FirebaseAuth.instance.signOut();
          rethrow;
        }
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          switch (e.code) {
            case 'invalid-credential':
            case 'invalid-login-credentials':
            case 'wrong-password':
            case 'user-not-found':
              error = 'Incorrect email or password.';
              break;

            case 'email-already-in-use':
              error = 'This email is already registered.';
              break;

            case 'weak-password':
              error = 'Use at least six characters.';
              break;

            case 'invalid-email':
              error = 'Enter a valid email address.';
              break;

            case 'network-request-failed':
              error = 'No internet connection. Please try again.';
              break;

            case 'too-many-requests':
              error = 'Too many attempts. Please try again later.';
              break;

            default:
              error = e.message ?? 'Authentication failed.';
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Could not complete the request. Check your connection.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });

        if (register) {
          widget.onRegistering(false);
        }
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 56,
                    color: Theme.of(context).colorScheme.primary,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Smart Campus',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    register
                        ? 'Create your student account'
                        : 'Sign in to your student account',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  if (register) ...[
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: password,
                    obscureText: hidden,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            hidden = !hidden;
                          });
                        },
                        icon: Icon(
                          hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),

                  if (error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: Text(
                      busy
                          ? 'Please wait...'
                          : register
                              ? 'Create account'
                              : 'Sign in',
                    ),
                  ),

                  TextButton(
                    onPressed: busy
                        ? null
                        : () {
                            setState(() {
                              register = !register;
                              error = '';
                            });
                          },
                    child: Text(
                      register
                          ? 'Already registered? Sign in'
                          : 'New student? Create an account',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}