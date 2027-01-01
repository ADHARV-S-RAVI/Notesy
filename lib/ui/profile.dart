import 'package:flutter/material.dart';
import '../data/account.dart';
import '../library_controller.dart';
import 'design.dart';

class Welcome extends StatelessWidget {
  const Welcome({
    super.key,
    required this.model,
    required this.accounts,
    required this.user,
    required this.configError,
  });
  final LibraryController model;
  final Accounts? accounts;
  final Identity? user;
  final bool configError;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: Wordmark()),
                const SizedBox(height: 28),
                const Center(child: BookArt(width: 214)),
                const SizedBox(height: 20),
                Text(
                  'Your study space',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  user == null
                      ? 'Create a personal library on this device.\nStart by adding your subjects.'
                      : 'Signed in as ${user!.email}\nChoose a name for your local library.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 26),
                NameForm(model: model),
                if (configError)
                  const Text(
                    'Account connection unavailable. You can still use this device.',
                  ),
                if (accounts != null)
                  AccountAction(accounts: accounts!, signedIn: user != null),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class NameForm extends StatefulWidget {
  const NameForm({super.key, required this.model, this.edit = false});
  final LibraryController model;
  final bool edit;
  @override
  State<NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<NameForm> {
  late final name = TextEditingController(text: widget.model.name);
  String? error;
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.model.setProfile(name.text, widget.model.mode);
      if (mounted && widget.edit) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = name.text.trim().isEmpty
              ? 'Enter your name.'
              : 'Could not save your profile. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: name,
        textCapitalization: TextCapitalization.words,
        maxLength: 40,
        onSubmitted: (_) => save(),
        decoration: InputDecoration(
          labelText: 'Your name',
          errorMaxLines: 3,
          errorText: error,
          counterText: '',
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: busy ? null : save,
        child: Text(widget.edit ? 'Save name' : 'Create library'),
      ),
    ],
  );
}

class AccountAction extends StatelessWidget {
  const AccountAction({
    super.key,
    required this.accounts,
    required this.signedIn,
  });
  final Accounts accounts;
  final bool signedIn;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async {
      if (!signedIn) {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => _Login(accounts)),
        );
        return;
      }
      try {
        await accounts.signOut();
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not sign out. Please retry.')),
          );
        }
      }
    },
    child: Text(signedIn ? 'Sign out' : 'Sign in or register'),
  );
}

class _Login extends StatefulWidget {
  const _Login(this.accounts);
  final Accounts accounts;
  @override
  State<_Login> createState() => _LoginState();
}

class _LoginState extends State<_Login> {
  final email = TextEditingController(), password = TextEditingController();
  bool register = false, busy = false;
  String? message;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.text.trim()) ||
        password.text.isEmpty ||
        (register && password.text.length < 8)) {
      setState(
        () => message = register
            ? 'Enter a valid email and at least 8 password characters.'
            : 'Enter an email and password.',
      );
      return;
    }
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final active = await widget.accounts.authenticate(
        email.text.trim(),
        password.text,
        register: register,
      );
      if (!active && mounted) {
        setState(() {
          message = 'Check your email to confirm, then sign in.';
          password.clear();
          register = false;
        });
      }
    } catch (error) {
      if (mounted) setState(() => message = authenticationMessage(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Wordmark()),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            register ? 'Create account' : 'Welcome back',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 12),
          const Text(
            'Account libraries stay separate on this device. Signing in does not upload your library.',
          ),
          const SizedBox(height: 24),
          TextField(
            controller: email,
            enabled: !busy,
            autocorrect: false,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: password,
            enabled: !busy,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Password'),
            onSubmitted: (_) => submit(),
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(message!),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(
              busy
                  ? 'Connecting…'
                  : register
                  ? 'Register'
                  : 'Sign in',
            ),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => setState(() {
                    register = !register;
                    message = null;
                  }),
            child: Text(
              register ? 'Use an existing account' : 'Create an account',
            ),
          ),
        ],
      ),
    ),
  );
}
