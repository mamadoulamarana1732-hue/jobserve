import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/offer.dart';
import '../services/api_service.dart';
import '../style_constants.dart';
import 'offer_detail.dart';

const statusIds = {
  'Postulé': 1,
  'Relancé': 2,
  'Entretien': 3,
  'Offre reçue': 4,
  'Accepté': 5,
  'Refusé': 6,
  'Abandonné': 7,
};

class ApplicationFormPage extends StatefulWidget {
  const ApplicationFormPage({super.key});

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  final ApiService api = ApiService();
  final statuses =
  applicationStatuses.where((status) => status != noApplication).toList();

  List<Offer> availableOffers = [];
  bool loading = true;
  bool saving = false;
  String? error;

  int? selectedOfferId;
  DateTime appliedForAt = DateTime.now();
  String status = 'Postulé';

  @override
  void initState() {
    super.initState();
    loadOffers();
  }

  Future<void> loadOffers() async {
    try {
      final offers = await api.fetchOffers();
      if (!mounted) return;
      setState(() {
        availableOffers =
            offers.where((offer) => offer.application == null).toList();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: appliedForAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => appliedForAt = picked);
    }
  }

  // Fonction d'ajout : envoie la candidature au back (POST /api/application)
  Future<void> save() async {
    final offerId = selectedOfferId;
    final statusId = statusIds[status];
    if (offerId == null || statusId == null) return;

    setState(() => saving = true);
    try {
      await api.createApplication(
        offerId: offerId,
        statusId: statusId,
        appliedForAt: appliedForAt,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Ajouter une candidature')),
      body: ListView(
        padding: const EdgeInsets.all(margin),
        children: [
          if (error != null)
            Text('Erreur : $error')
          else if (availableOffers.isEmpty)
            const Text('Toutes les offres ont déjà une candidature.')
          else
            DropdownButtonFormField<int>(
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Offre',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final offer in availableOffers)
                  DropdownMenuItem(
                    value: offer.id,
                    child: Text('${offer.title} · ${offer.company.name}'),
                  ),
              ],
              onChanged: (id) => setState(() => selectedOfferId = id),
            ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text("Date d'envoi : ${formatDate(appliedForAt)}"),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: status,
            decoration: const InputDecoration(
              labelText: 'Statut',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final option in statuses)
                DropdownMenuItem(value: option, child: Text(option)),
            ],
            onChanged: (option) {
              if (option != null) setState(() => status = option);
            },
          ),
          const SizedBox(height: margin),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: blue),
              onPressed: (selectedOfferId == null || saving) ? null : save,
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