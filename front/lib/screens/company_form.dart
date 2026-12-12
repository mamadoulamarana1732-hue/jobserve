import 'package:material_ui/material_ui.dart';

import '../models/company.dart';
import '../services/api_service.dart';
import '../style_constants.dart';

class CompanyFormPage extends StatefulWidget {
  final Company? company;

  const CompanyFormPage({super.key, this.company});

  @override
  State<CompanyFormPage> createState() => _CompanyFormPageState();
}

class _CompanyFormPageState extends State<CompanyFormPage> {
  late final TextEditingController nameController;
  late final TextEditingController cityController;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.company?.name);
    cityController = TextEditingController(text: widget.company?.city);
  }

  @override
  void dispose() {
    nameController.dispose();
    cityController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final name = nameController.text.trim();
    final city = cityController.text.trim().isEmpty
        ? null
        : cityController.text.trim();
    final existing = widget.company;

    setState(() => saving = true);
    try {
      if (existing == null) {
        // Création : envoyée au back, enregistrée en base
        await ApiService().createCompany(
          Company(id: 0, name: name, city: city, createdAt: DateTime.now()),
        );
      } else {
        // Modification : envoyée au back (PUT /api/company/{id})
        existing.name = name;
        existing.city = city;
        await ApiService().updateCompany(existing);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true); // true = il faut recharger la liste
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave = nameController.text.trim().isNotEmpty && !saving;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.company == null
              ? 'Ajouter une entreprise'
              : "Modifier l'entreprise",
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(margin),
        children: [
          TextField(
            controller: nameController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Nom',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: cityController,
            decoration: const InputDecoration(
              labelText: 'Ville (facultatif)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: margin),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: green),
              onPressed: canSave ? save : null,
              child: saving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Enregistrer'),
            ),
          ),
        ],
      ),
    );
  }
}