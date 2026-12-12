import 'package:material_ui/material_ui.dart';

import '../models/company.dart';
import '../models/offer.dart';
import '../services/api_service.dart';
import '../style_constants.dart';
import '../widgets/rating_slider.dart';

class OfferFormPage extends StatefulWidget {
  final Offer? offer;
  final List<Company> companies;

  const OfferFormPage({
    super.key,
    this.offer,
    required this.companies,
  });

  @override
  State<OfferFormPage> createState() => _OfferFormPageState();
}

class _OfferFormPageState extends State<OfferFormPage> {
  final ApiService api = ApiService();

  late final TextEditingController titleController;

  Company? selectedCompany;

  late int rating;
  late bool isSpeculative;
  late bool hasConnection;
  late bool hasCorrectDiplomaLevel;
  late bool gotJobInterview;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    final offer = widget.offer;

    titleController = TextEditingController(
      text: offer?.title ?? '',
    );

    // Retrouver l'entreprise dans la liste
    if (offer != null) {
      for (final company in widget.companies) {
        if (company.id == offer.company.id) {
          selectedCompany = company;
          break;
        }
      }
    }

    rating = offer?.rating ?? 5;
    isSpeculative = offer?.isSpeculative ?? false;
    hasConnection = offer?.hasConnection ?? false;
    hasCorrectDiplomaLevel =
        offer?.hasCorrectDiplomaLevel ?? false;
    gotJobInterview = offer?.gotJobInterview ?? false;
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  // Ajouter ou modifier une offre dans la BDD
  Future<void> save() async {
    final company = selectedCompany;
    final title = titleController.text.trim();

    if (company == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une entreprise'),
        ),
      );
      return;
    }

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le titre de l’offre'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final now = DateTime.now();
      final existing = widget.offer;

      final newOffer = Offer(
        id: existing?.id ?? 0,
        title: title,
        company: company,
        rating: rating,
        probability: existing?.probability ?? 1,
        isSpeculative: isSpeculative,
        hasConnection: hasConnection,
        hasCorrectDiplomaLevel: hasCorrectDiplomaLevel,
        gotJobInterview: gotJobInterview,
        createdAt: existing?.createdAt ?? now,
        lastUpdatedAt: now,
      );

      if (existing == null) {
        // Création : POST /api/offer
        await api.createOffer(newOffer);
      } else {
        // Modification : PUT /api/offer/{id}
        await api.updateOffer(existing.id, newOffer);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offre enregistrée avec succès !'),
        ),
      );

      Navigator.of(context).pop(true);

    } catch (e) {
      print('Erreur lors de l’enregistrement : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget buildSwitch(
      String label,
      bool value,
      ValueChanged<bool> onChanged,
      ) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: isLoading ? null : onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSave =
        titleController.text.trim().isNotEmpty &&
            selectedCompany != null &&
            !isLoading;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: Text(
          widget.offer == null
              ? 'Ajouter une offre'
              : "Modifier l'offre",
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(margin),
        children: [
          TextField(
            controller: titleController,
            enabled: !isLoading,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: "Titre de l'offre",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<Company>(
            isExpanded: true,
            initialValue: selectedCompany,
            decoration: const InputDecoration(
              labelText: 'Entreprise',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final company in widget.companies)
                DropdownMenuItem(
                  value: company,
                  child: Text(company.name),
                ),
            ],
            onChanged: isLoading
                ? null
                : (company) {
              setState(() {
                selectedCompany = company;
              });
            },
          ),

          const SizedBox(height: 16),

          RatingSlider(
            value: rating,
            color: blue,
            onChanged: isLoading
                ? (_) {}
                : (value) => setState(() => rating = value),
          ),

          buildSwitch(
            'Offre spontanée',
            isSpeculative,
                (value) => setState(() => isSpeculative = value),
          ),

          buildSwitch(
            "Contact dans l'entreprise",
            hasConnection,
                (value) => setState(() => hasConnection = value),
          ),

          buildSwitch(
            'Niveau de diplôme adapté',
            hasCorrectDiplomaLevel,
                (value) => setState(
                  () => hasCorrectDiplomaLevel = value,
            ),
          ),

          buildSwitch(
            'Entretien obtenu',
            gotJobInterview,
                (value) => setState(
                  () => gotJobInterview = value,
            ),
          ),

          const SizedBox(height: margin),

          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: blue,
              ),
              onPressed: canSave ? save : null,
              child: isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : const Text('Enregistrer'),
            ),
          ),
        ],
      ),
    );
  }
}
