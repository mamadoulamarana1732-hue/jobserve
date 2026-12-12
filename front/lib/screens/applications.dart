import 'package:material_ui/material_ui.dart';

import '../models/offer.dart';
import '../models/company.dart';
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

      final fetchedOffers = await api.fetchOffers();
      final fetchedCompanies = await api.fetchCompanies();

      if (!mounted) return;

      setState(() {
        offers = fetchedOffers;
        companies = fetchedCompanies;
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

  // Modifier le statut d'une candidature
  void changeStatus(Offer offer, String status) {
    final now = DateTime.now();

    setState(() {
      offer.application!.status = status;
      offer.application!.lastUpdatedAt = now;
      offer.lastUpdatedAt = now;
    });
  }

  // Construire les cartes des candidatures
  List<Widget> buildCards() {
    return [
      for (final offer in offers)
        if (offer.application != null)
          ApplicationCard(
            title: offer.title,
            subtitle: offer.company.name,
            status: offer.application!.status,
            onTap: () => openDetail(offer),
            onStatusChanged: (status) {
              changeStatus(offer, status);
            },
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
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

    return Container(
      padding: const EdgeInsets.all(margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: blue,
            ),
            onPressed: openForm,
            child: const Text('Ajouter une candidature'),
          ),
          const SizedBox(height: margin),
          Expanded(
            child: offers.any((offer) => offer.application != null)
                ? ListView(
              children: buildCards(),
            )
                : const Center(
              child: Text('Aucune candidature pour le moment.'),
            ),
          ),
        ],
      ),
    );
  }
}
