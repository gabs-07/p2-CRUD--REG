import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoggedIn = false;
  String? _username;

  @override
  void initState() {
    super.initState();
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final loggedIn = await AuthService.instance.isLoggedIn();
    final username = await AuthService.instance.username;
    setState(() {
      _isLoggedIn = loggedIn;
      _username = username;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tareas App')),
      drawer: AppDrawer(
        isLoggedIn: _isLoggedIn,
        username: _username,
        onLogout: _loadAuthState,
      ),
      body: RefreshIndicator(
        onRefresh: _loadAuthState,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 40),
            Icon(
              Icons.checklist_rtl,
              size: 96,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              _isLoggedIn
                  ? 'Bienvenido, $_username'
                  : 'Bienvenido a Tareas App',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              _isLoggedIn
                  ? 'Usa el menú para administrar tus tareas.'
                  : 'Inicia sesión o regístrate desde el menú para empezar a administrar tus tareas.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
