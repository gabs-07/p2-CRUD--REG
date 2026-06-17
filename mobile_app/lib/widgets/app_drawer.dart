import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/tasks_screen.dart';

/// Menu desplegable que da acceso a Inicio de Sesion, Registro de Usuario
/// y Operaciones CRUD, segun lo solicitado en la Practica 2.
class AppDrawer extends StatelessWidget {
  final bool isLoggedIn;
  final String? username;
  final VoidCallback? onLogout;

  const AppDrawer({
    super.key,
    required this.isLoggedIn,
    this.username,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  isLoggedIn ? 'Hola, ${username ?? ''}' : 'Tareas App',
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            if (!isLoggedIn) ...[
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Inicio de Sesión'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_add),
                title: const Text('Registro de Usuario'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  );
                },
              ),
            ],
            if (isLoggedIn) ...[
              ListTile(
                leading: const Icon(Icons.checklist),
                title: const Text('Operaciones CRUD'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TasksScreen()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Cerrar Sesión'),
                onTap: () async {
                  await AuthService.instance.logout();
                  if (onLogout != null) onLogout!();
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
