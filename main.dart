import 'package:flutter/material.dart';

void main() => runApp(const Momiluz());

/// Protótipo: os dados ficam na memória e somem ao fechar o app.
class Conta {
  Conta(this.nome, this.usuario, this.email, this.senha);
  final String nome, usuario, email, senha;
}

class Post {
  Post(this.autor, this.texto);
  final String autor, texto;
  bool curtido = false;
}

final contas = <Conta>[];
final posts = <Post>[Post('momiluz', 'Bem-vindo! Publique seu primeiro momento.')];

class Momiluz extends StatelessWidget {
  const Momiluz({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Momiluz',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF00796B)),
        home: const Login(),
      );
}

void aviso(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}

Widget campo(TextEditingController c, String rotulo, {bool oculto = false}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        obscureText: oculto,
        decoration: InputDecoration(
            labelText: rotulo, border: const OutlineInputBorder()),
      ),
    );

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final usuario = TextEditingController();
  final senha = TextEditingController();

  void entrar() {
    final u = usuario.text.trim().toLowerCase();
    for (final c in contas) {
      if ((c.usuario == u || c.email == u) && c.senha == senha.text) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => Inicio(conta: c)));
        return;
      }
    }
    aviso(context, 'Usuário ou senha incorretos');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              const Text('Momiluz',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              campo(usuario, 'Usuário ou e-mail'),
              campo(senha, 'Senha', oculto: true),
              FilledButton(onPressed: entrar, child: const Text('Entrar')),
              TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const Cadastro())),
                child: const Text('Criar conta'),
              ),
            ],
          ),
        ),
      );
}

class Cadastro extends StatefulWidget {
  const Cadastro({super.key});
  @override
  State<Cadastro> createState() => _CadastroState();
}

class _CadastroState extends State<Cadastro> {
  final nome = TextEditingController();
  final usuario = TextEditingController();
  final email = TextEditingController();
  final senha = TextEditingController();
  DateTime? nascimento;

  Future<void> escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (data != null) setState(() => nascimento = data);
  }

  void criar() {
    final u = usuario.text.trim().toLowerCase();
    final e = email.text.trim().toLowerCase();
    final hoje = DateTime.now();
    final limite = DateTime(hoje.year - 18, hoje.month, hoje.day);

    if (nome.text.trim().isEmpty || u.isEmpty || !e.contains('@')) {
      aviso(context, 'Preencha nome, usuário e um e-mail válido');
    } else if (senha.text.length < 8) {
      aviso(context, 'A senha precisa de 8 caracteres ou mais');
    } else if (nascimento == null || nascimento!.isAfter(limite)) {
      aviso(context, 'Esta versão de teste é só para maiores de 18 anos');
    } else if (contas.any((c) => c.usuario == u || c.email == e)) {
      aviso(context, 'Usuário ou e-mail já cadastrado');
    } else {
      contas.add(Conta(nome.text.trim(), u, e, senha.text));
      aviso(context, 'Conta criada! Agora é só entrar.');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Criar conta')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            campo(nome, 'Nome'),
            campo(usuario, 'Nome de usuário'),
            campo(email, 'E-mail'),
            campo(senha, 'Senha', oculto: true),
            OutlinedButton(
              onPressed: escolherData,
              child: Text(nascimento == null
                  ? 'Data de nascimento'
                  : '${nascimento!.day}/${nascimento!.month}/${nascimento!.year}'),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: criar, child: const Text('Cadastrar')),
          ],
        ),
      );
}

class Inicio extends StatefulWidget {
  const Inicio({super.key, required this.conta});
  final Conta conta;
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int aba = 0;
  final texto = TextEditingController();

  void publicar() {
    if (texto.text.trim().isEmpty) return;
    setState(() {
      posts.insert(0, Post(widget.conta.usuario, texto.text.trim()));
      texto.clear();
      aba = 0;
    });
  }

  Widget cartao(Post p) => Card(
        margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        child: ListTile(
          title: Text('@${p.autor}'),
          subtitle: Text(p.texto),
          trailing: IconButton(
            tooltip: 'Curtir',
            icon: Icon(p.curtido ? Icons.star : Icons.star_border),
            onPressed: () => setState(() => p.curtido = !p.curtido),
          ),
        ),
      );

  Widget corpo() {
    if (aba == 1) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          campo(texto, 'O que você quer compartilhar?'),
          FilledButton(onPressed: publicar, child: const Text('Publicar')),
        ],
      );
    }
    final lista = aba == 0
        ? posts
        : posts.where((p) => p.autor == widget.conta.usuario).toList();
    return ListView(
      children: [
        if (aba == 2)
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(widget.conta.nome),
            subtitle: Text('${lista.length} publicações'),
          ),
        ...lista.map(cartao),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Momiluz'),
          actions: [
            IconButton(
              tooltip: 'Sair',
              icon: const Icon(Icons.logout),
              onPressed: () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const Login())),
            ),
          ],
        ),
        body: corpo(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: aba,
          onDestinationSelected: (i) => setState(() => aba = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.wb_sunny), label: 'Momentos'),
            NavigationDestination(icon: Icon(Icons.edit), label: 'Criar'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Eu'),
          ],
        ),
      );
}

name: Gerar APK
on:
  push:
  workflow_dispatch:

jobs:
  apk:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "17"
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter create --platforms=android --org com.meuapp --project-name momiluz .
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: momiluz-apk
          path: build/app/outputs/flutter-apk/app-release.apk

name: momiluz
description: Momiluz - rede social (prototipo)
publish_to: none
version: 0.1.0+1

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter

flutter:
  uses-material-design: true
