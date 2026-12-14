import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const AutoGestionApp());
}

const Color azul = Color(0xFF12345A);
const Color fondo = Color(0xFFF4F6FA);

class Solicitud {
  final String departamentoSolicita;
  final String departamentoDestino;
  final String asunto;
  final String descripcion;
  final String prioridad;
  String estado;

  Solicitud({
    required this.departamentoSolicita,
    required this.departamentoDestino,
    required this.asunto,
    required this.descripcion,
    required this.prioridad,
    this.estado = 'Nueva',
  });
}

List<Solicitud> solicitudesRegistradas = [];

class AutoGestionApp extends StatelessWidget {
  const AutoGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AutoGestión',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: azul),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final correoController = TextEditingController();
  final passwordController = TextEditingController();
  bool ocultarPassword = true;

  @override
  void dispose() {
    correoController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void ingresar() {
    if (correoController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa el correo y la contraseña')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MenuPrincipal()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.directions_car_filled, size: 75, color: azul),
                const SizedBox(height: 15),
                const Text(
                  'AutoGestión',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: azul,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sistema de gestión de solicitudes internas',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: correoController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: const Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: passwordController,
                  obscureText: ocultarPassword,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        ocultarPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          ocultarPassword = !ocultarPassword;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: ingresar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azul,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Iniciar sesión',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Acceso exclusivo para colaboradores',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MenuPrincipal extends StatelessWidget {
  const MenuPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: azul,
        foregroundColor: Colors.white,
        title: const Text('AutoGestión'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¡Bienvenido!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: azul,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Sistema de gestión de solicitudes internas',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 25),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
              children: [
                opcion(
                  context,
                  Icons.add_circle_outline,
                  'Nueva solicitud',
                  'Registrar petición',
                ),
                opcion(
                  context,
                  Icons.assignment_outlined,
                  'Mis solicitudes',
                  'Consultar registros',
                ),
                opcion(
                  context,
                  Icons.track_changes,
                  'Seguimiento',
                  'Revisar estados',
                ),
                opcion(
                  context,
                  Icons.business_outlined,
                  'Departamentos',
                  'Áreas de trabajo',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.notifications_none, color: azul),
                title: const Text('Notificaciones'),
                subtitle: const Text('Consultar avisos'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  abrirSeccion(context, 'Notificaciones');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget opcion(
    BuildContext context,
    IconData icono,
    String titulo,
    String descripcion,
  ) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => abrirSeccion(context, titulo),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icono, size: 38, color: azul),
              const SizedBox(height: 12),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: azul,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                descripcion,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void abrirSeccion(BuildContext context, String titulo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          if (titulo == 'Nueva solicitud') {
            return const NuevaSolicitudScreen();
          }

          if (titulo == 'Mis solicitudes') {
            return const MisSolicitudesScreen();
          }
          if (titulo == 'Seguimiento') {
            return const SeguimientoScreen();
          }
          if (titulo == 'Notificaciones') {
            return const NotificacionesScreen();
          }
          return SeccionScreen(titulo: titulo);
        },
      ),
    );
  }
}

class SeccionScreen extends StatelessWidget {
  final String titulo;

  const SeccionScreen({super.key, required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: Text(titulo),
        backgroundColor: azul,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '$titulo\n\nEsta sección está en construcción.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              color: azul,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class NuevaSolicitudScreen extends StatefulWidget {
  const NuevaSolicitudScreen({super.key});

  @override
  State<NuevaSolicitudScreen> createState() => _NuevaSolicitudScreenState();
}

class _NuevaSolicitudScreenState extends State<NuevaSolicitudScreen> {
  final _formKey = GlobalKey<FormState>();

  final asuntoController = TextEditingController();
  final descripcionController = TextEditingController();

  String? departamentoSolicita;
  String? departamentoDestino;
  String? prioridad;

  final departamentos = ['Ventas', 'Servicio', 'Administración', 'Sistemas'];

  @override
  void dispose() {
    asuntoController.dispose();
    descripcionController.dispose();
    super.dispose();
  }

  Future<void> registrarSolicitud() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final nuevaSolicitud = Solicitud(
      departamentoSolicita: departamentoSolicita!,
      departamentoDestino: departamentoDestino!,
      asunto: asuntoController.text.trim(),
      descripcion: descripcionController.text.trim(),
      prioridad: prioridad!,
    );

    try {
      await FirebaseFirestore.instance.collection('solicitudes').add({
        'departamentoSolicita': nuevaSolicitud.departamentoSolicita,
        'departamentoDestino': nuevaSolicitud.departamentoDestino,
        'asunto': nuevaSolicitud.asunto,
        'descripcion': nuevaSolicitud.descripcion,
        'prioridad': nuevaSolicitud.prioridad,
        'estado': nuevaSolicitud.estado,
      });

      solicitudesRegistradas.add(nuevaSolicitud);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Solicitud registrada correctamente!')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar la solicitud: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Text('Nueva solicitud'),
        backgroundColor: azul,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Registrar solicitud',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: azul,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Completa los siguientes datos para registrar una petición interna.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 25),

              const Text('Departamento solicitante'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: departamentoSolicita,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                hint: const Text('Selecciona un departamento'),
                items: departamentos.map((departamento) {
                  return DropdownMenuItem(
                    value: departamento,
                    child: Text(departamento),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    departamentoSolicita = valor;
                  });
                },
                validator: (valor) =>
                    valor == null ? 'Selecciona un departamento' : null,
              ),

              const SizedBox(height: 20),
              const Text('Departamento destinatario'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: departamentoDestino,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                hint: const Text('Selecciona un departamento'),
                items: departamentos.map((departamento) {
                  return DropdownMenuItem(
                    value: departamento,
                    child: Text(departamento),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    departamentoDestino = valor;
                  });
                },
                validator: (valor) =>
                    valor == null ? 'Selecciona un departamento' : null,
              ),

              const SizedBox(height: 20),
              const Text('Asunto'),
              const SizedBox(height: 8),
              TextFormField(
                controller: asuntoController,
                decoration: const InputDecoration(
                  hintText: 'Ej. Solicitud de apoyo técnico',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Escribe el asunto de la solicitud';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),
              const Text('Descripción'),
              const SizedBox(height: 8),
              TextFormField(
                controller: descripcionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Describe detalladamente tu solicitud...',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Escribe una descripción';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),
              const Text('Prioridad'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: prioridad,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                hint: const Text('Selecciona la prioridad'),
                items: ['Baja', 'Media', 'Alta'].map((nivel) {
                  return DropdownMenuItem(value: nivel, child: Text(nivel));
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    prioridad = valor;
                  });
                },
                validator: (valor) =>
                    valor == null ? 'Selecciona una prioridad' : null,
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: registrarSolicitud,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Registrar solicitud'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azul,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MisSolicitudesScreen extends StatelessWidget {
  const MisSolicitudesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Text('Mis solicitudes'),
        backgroundColor: azul,
        foregroundColor: Colors.white,
      ),
      body: solicitudesRegistradas.isEmpty
          ? const Center(
              child: Text('Todavía no tienes solicitudes registradas.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: solicitudesRegistradas.length,
              itemBuilder: (context, index) {
                final solicitud = solicitudesRegistradas[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment_outlined, color: azul),
                    title: Text(solicitud.asunto),
                    subtitle: Text(
                      '${solicitud.departamentoDestino} • '
                      '${solicitud.prioridad} • '
                      '${solicitud.estado}',
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class SeguimientoScreen extends StatefulWidget {
  const SeguimientoScreen({super.key});

  @override
  State<SeguimientoScreen> createState() => _SeguimientoScreenState();
}

class _SeguimientoScreenState extends State<SeguimientoScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Text('Seguimiento de solicitudes'),
        backgroundColor: azul,
        foregroundColor: Colors.white,
      ),
      body: solicitudesRegistradas.isEmpty
          ? const Center(
              child: Text('No hay solicitudes para dar seguimiento.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: solicitudesRegistradas.length,
              itemBuilder: (context, index) {
                final solicitud = solicitudesRegistradas[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.track_changes, color: azul),
                    title: Text(solicitud.asunto),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Destino: ${solicitud.departamentoDestino}'),
                        const SizedBox(height: 8),
                        const Text(
                          'Cambiar estado:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        DropdownButton<String>(
                          value: solicitud.estado,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                              value: 'Nueva',
                              child: Text('Nueva'),
                            ),
                            DropdownMenuItem(
                              value: 'En proceso',
                              child: Text('En proceso'),
                            ),
                            DropdownMenuItem(
                              value: 'Pendiente',
                              child: Text('Pendiente'),
                            ),
                            DropdownMenuItem(
                              value: 'Resuelta',
                              child: Text('Resuelta'),
                            ),
                          ],
                          onChanged: (nuevoEstado) {
                            if (nuevoEstado != null) {
                              setState(() {
                                solicitud.estado = nuevoEstado;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Text('Notificaciones'),
        backgroundColor: azul,
        foregroundColor: Colors.white,
      ),
      body: solicitudesRegistradas.isEmpty
          ? const Center(child: Text('No tienes notificaciones nuevas.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: solicitudesRegistradas.length,
              itemBuilder: (context, index) {
                final solicitud = solicitudesRegistradas[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.notifications_active_outlined,
                      color: azul,
                    ),
                    title: Text(solicitud.asunto),
                    subtitle: Text('Tu solicitud está: ${solicitud.estado}'),
                  ),
                );
              },
            ),
    );
  }
}
