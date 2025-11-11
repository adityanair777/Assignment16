import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const App());
}

class Auth {
  final FirebaseAuth _a = FirebaseAuth.instance;
  Stream<User?> get changes => _a.authStateChanges();
  Future<UserCredential> register(String e, String p) =>
      _a.createUserWithEmailAndPassword(email: e, password: p);
  Future<UserCredential> signIn(String e, String p) =>
      _a.signInWithEmailAndPassword(email: e, password: p);
  Future<void> signOut() => _a.signOut();
  Future<void> reset(String e) => _a.sendPasswordResetEmail(email: e);
  User? get user => _a.currentUser;
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Auth();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Assign16',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: StreamBuilder<User?>(
        stream: auth.changes,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.active) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final u = snap.data;
          return u == null ? AuthScreen(auth: auth) : ProfileScreen(auth: auth);
        },
      ),
    );
  }
}

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key, required this.auth});
  final Auth auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up/in Interface')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RegisterBox(auth: auth),
                const SizedBox(height: 24),
                SignInBox(auth: auth), 
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterBox extends StatefulWidget {
  const RegisterBox({super.key, required this.auth});
  final Auth auth;

  @override
  State<RegisterBox> createState() => _RegisterBoxState();
}

class _RegisterBoxState extends State<RegisterBox> {
  final keyForm = GlobalKey<FormState>();
  final cEmail = TextEditingController();
  final cPass = TextEditingController();
  String msg = 'Please Register';

  @override
  void dispose() {
    cEmail.dispose();
    cPass.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!keyForm.currentState!.validate()) return;
    try {
      await widget.auth.register(cEmail.text.trim(), cPass.text);
      setState(() => msg = 'Successfully registered ${cEmail.text.trim()}');
    } on FirebaseAuthException {
      setState(() => msg = 'Registration failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: keyForm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Register', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: cEmail,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Please enter some text';
                  final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(t);
                  return ok ? null : 'Enter a valid email like test@gsu.com';
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: cPass,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) {
                  final t = v ?? '';
                  if (t.isEmpty) return 'Please enter some text';
                  if (t.length < 6) return 'Password should be 6 characters or more';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _register, child: const Text('Submit')),
              const SizedBox(height: 8),
              Text(
                msg,
                textAlign: TextAlign.center,
                style: TextStyle(color: msg.startsWith('Successfully') ? Colors.green : Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SignInBox extends StatefulWidget {
  const SignInBox({super.key, required this.auth});
  final Auth auth;

  @override
  State<SignInBox> createState() => _SignInBoxState();
}

class _SignInBoxState extends State<SignInBox> {
  final keyForm = GlobalKey<FormState>();
  final cEmail = TextEditingController();
  final cPass = TextEditingController();
  String msg = 'Please sign in';

  @override
  void dispose() {
    cEmail.dispose();
    cPass.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!keyForm.currentState!.validate()) return;
    try {
      await widget.auth.signIn(cEmail.text.trim(), cPass.text);
      setState(() => msg = 'Successfully signed in ${cEmail.text.trim()}');
    } on FirebaseAuthException {
      setState(() => msg = 'Sign in failed');
    }
  }

  Future<void> _reset() async {
    final email = cEmail.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your email first')));
      return;
    }
    await widget.auth.reset(email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset email sent')));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: keyForm,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Sign in', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: cEmail,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Please enter some text';
                  final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(t);
                  return ok ? null : 'Enter a valid email like test@gsu.com';
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: cPass,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) {
                  final t = v ?? '';
                  if (t.isEmpty) return 'Please enter some text';
                  if (t.length < 6) return 'Password should be 6 characters or more';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _signIn, child: const Text('Submit')),
              TextButton(onPressed: _reset, child: const Text('Forgot password?')),
              const SizedBox(height: 8),
              Text(
                msg,
                textAlign: TextAlign.center,
                style: TextStyle(color: msg.startsWith('Successfully') ? const Color.fromARGB(255, 132, 252, 136) : const Color.fromARGB(255, 131, 9, 0)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.auth});
  final Auth auth;

  @override
  Widget build(BuildContext context) {
    final email = auth.user?.email ?? '(no email)';
    Future<void> changePassword() async {
      await auth.reset(email);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset email sent')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          TextButton(
            onPressed: () async => auth.signOut(),
            child: const Text('Sign Out'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('signed in as:\n$email', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 16),
                FilledButton.tonal(onPressed: changePassword, child: const Text('Change password (email link)')),
                const SizedBox(height: 12),
                const Text(
                  "You'll be recieving an email shortly, please try again if you don't get one within 60 seconds.",
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
