import 'package:material_ui/material_ui.dart' hide Card;

import '../models/application.dart';
import '../models/company.dart';
import '../models/offer.dart';
import '../services/api_service.dart';
import '../style_constants.dart';
import '../widgets/card.dart';
import '../widgets/confirmation.dart';
import '../widgets/info.dart';
import 'company_form.dart';
import 'offer_detail.dart';

class CompanyDetailPage extends StatefulWidget {
  final Company company;

  const CompanyDetailPage({
    super.key,
    required this.company,
  });

  @override
  State<CompanyDetailPage> createState() => _CompanyDetailPageState();
}

class _CompanyDetailPageState extends State<CompanyDetailPage> {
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

  // Récupérer les offres de cette entreprise
  List<Offer> companyOffers() {
    return offers
        .where((offer) => offer.company.id == widget.company.id)
        .toList();
  }

  // Modifier une entreprise
  Future<void> edit() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CompanyFormPage(
          company: widget.company,
        ),
      ),
    );

    if (!mounted) return;

    await loadData();
  }

  // Supprimer une entreprise
  Future<void> delete() async {
    final count = companyOffers().length;

    final message = count == 0
        ? 'Cette action est définitive.'
        : count == 1
        ? 'Son offre et sa candidature éventuelle seront aussi supprimées. Cette action est définitive.'
        : 'Ses $count offres et leurs candidatures éventuelles seront aussi supprimées. Cette action est définitive.';

    final confirmed = await confirmDeletion(
      context,
      title: 'Supprimer ${widget.company.name} ?',
      message: message,
    );

    if (!confirmed) return;

    // La suppression nécessite une méthode deleteCompany
    // dans ApiService et un endpoint correspondant dans Spring Boot.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "La suppression de l'entreprise n'est pas encore connectée à l'API.",
        ),
      ),
    );
  }

  // Ouvrir le détail d'une offre
  Future<void> openOffer(Offer offer) async {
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

  @override
  Widget build(BuildContext context) {
    final company = widget.company;

    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(company.name)),
        body: Center(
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
        ),
      );
    }

    final offersOfCompany = companyOffers();

    // Calculer la meilleure note parmi les offres de l'entreprise
    final score = offersOfCompany.isEmpty
        ? null
        : offersOfCompany
        .map((offer) => offer.rating)
        .reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(company.name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(margin),
        children: [
          Info(
            label: 'Nom',
            value: company.name,
          ),
          Info(
            label: 'Ville',
            value: company.city ?? 'Ville non renseignée',
          ),
          Info(
            label: 'Note (meilleure offre)',
            value: score == null ? '—' : '$score / 10',
          ),
          Info(
            label: 'Entreprise créée le',
            value: formatDate(company.createdAt),
          ),
          Info(
            label: "Nombre d'offres",
            value: '${offersOfCompany.length}',
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: green,
                ),
                onPressed: edit,
                child: const Text("Modifier l'entreprise"),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: delete,
                child: const Text("Supprimer l'entreprise"),
              ),
            ],
          ),

          const SizedBox(height: margin),

          const Text(
            'Offres',
            style: TextStyle(
              color: blue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          if (offersOfCompany.isEmpty)
            const Text('Aucune offre pour cette entreprise.'),

          for (final offer in offersOfCompany)
            Card(
              title: offer.title,
              subtitle: offer.company.name,
              badge: offer.application?.status ?? noApplication,
              color: blue,
              onTap: () => openOffer(offer),
            ),
        ],
      ),
    );
  }
}
