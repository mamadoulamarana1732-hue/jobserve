import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/company.dart';
import '../models/offer.dart';
import '../services/api_service.dart';
import '../style_constants.dart';
import '../widgets/application_card.dart';
import 'application_form.dart';
import 'offer_detail.dart';

class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({super.key});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  final ApiService api = ApiService();

  List<Offer> offers = [];
  List<Company> companies = [];

  bool loading = true;
  String? error;

  // Statuts sélectionnables dans le menu (sans "Pas de candidature")
  final List<String> selectableStatuses =
  applicationStatuses.where((s) => s != noApplication).toList();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Récupérer les offres et les entreprises depuis Spring Boot
  Future<void> loadData() async {
    try {
      setState(() {
        loading = true;
        error = null;
      });

      final results = await Future.wait([
        api.fetchOffers(),
        api.fetchCompanies(),
      ]);

      if (!mounted) return;

      setState(() {
        offers = results[0] as List<Offer>;
        companies = results[1] as List<Company>;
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

  // Ouvrir le formulaire d'ajout d'une candidature
  Future<void> openForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ApplicationFormPage(),
      ),
    );

    if (!mounted) return;

    await loadData();
  }

  // Ouvrir le détail d'une offre
  Future<void> openDetail(Offer offer) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OfferDetailPage(
          offer: offer,
          companies: companies,
        ),
      ),
    );

    if (!mounted) return;

    await loadData();
  }

  // Modifier le statut d'une candidature.
  // ATTENTION : modification locale uniquement, le back n'a pas encore
  // de PUT /api/application/{id}.
  void changeStatus(Offer offer, String status) {
    final application = offer.application;
    if (application == null) return;

    final now = DateTime.now();

    setState(() {
      application.status = status;
      application.lastUpdatedAt = now;
      offer.lastUpdatedAt = now;
    });
  }

  // Garantit que le statut transmis au menu existe dans la liste des options,
  // sinon le DropdownButton déclenche une assertion.
  String safeStatus(Application application) {
    final current = application.status.trim();
    if (selectableStatuses.contains(current)) {
      return current;
    }
    return selectableStatuses.first; // "Postulé" par défaut
  }

  // Construire les cartes des candidatures
  List<Widget> buildCards() {
    return [
      for (final offer in offers)
        if (offer.application != null)
          ApplicationCard(
            title: offer.title,
            subtitle: offer.company.name,
            status: safeStatus(offer.application!),
            onTap: () => openDetail(offer),
            onStatusChanged: (status) => changeStatus(offer, status),
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Erreur : $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: loadData,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final hasApplications = offers.any((offer) => offer.application != null);

    return Container(
      padding: const EdgeInsets.all(margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: blue),
            onPressed: openForm,
            child: const Text('Ajouter une candidature'),
          ),
          const SizedBox(height: margin),
          Expanded(
            child: hasApplications
                ? ListView(children: buildCards())
                : const Center(
              child: Text('Aucune candidature pour le moment.'),
            ),
          ),
        ],
      ),
    );
  }
}