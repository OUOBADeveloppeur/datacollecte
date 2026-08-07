import 'dart:io';
import 'package:flutter/material.dart';
import '../controleur/centre_controller.dart';
import '../model/centre_model.dart';

class ListScreen extends StatelessWidget {
  final CentreController controller;
  final VoidCallback onEdit;

  const ListScreen({
    super.key, 
    required this.controller,
    required this.onEdit,
  });

  void _showDeleteConfirmation(BuildContext context, CentreModel centre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Confirmer la suppression", style: TextStyle(color: Color(0xFF1E3A8A))),
        content: Text("Voulez-vous vraiment supprimer définitivement le centre '${centre.centerName}' de la base de données locale ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await controller.deleteLocalRecord(centre.id!);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Centre supprimé localement."),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }

  void _showDetailsBottomSheet(BuildContext context, CentreModel centre) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          centre.centerName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: centre.isSynced ? Colors.green.withOpacity(0.1) : Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: centre.isSynced ? Colors.green : Colors.amber,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              centre.isSynced ? Icons.check_circle : Icons.cloud_off,
                              color: centre.isSynced ? Colors.green : Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              centre.isSynced ? 'Synchronisé' : 'En attente',
                              style: TextStyle(
                                color: centre.isSynced ? Colors.green : Colors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 220,
                    child: Row(
                      children: [
                        // First photo
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (centre.centerPhotoPath != null && File(centre.centerPhotoPath!).existsSync()) {
                                _showFullScreenImage(context, File(centre.centerPhotoPath!));
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                color: Colors.grey.shade100,
                                child: (centre.centerPhotoPath != null && File(centre.centerPhotoPath!).existsSync())
                                    ? Image.file(
                                        File(centre.centerPhotoPath!),
                                        fit: BoxFit.cover,
                                      )
                                    : const Center(
                                        child: Text("Aucune photo", style: TextStyle(color: Colors.grey)),
                                      ),
                              ),
                            ),
                          ),
                        ),

                        // Second photo
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (centre.centerPhoto2Path != null && File(centre.centerPhoto2Path!).existsSync()) {
                                _showFullScreenImage(context, File(centre.centerPhoto2Path!));
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                margin: const EdgeInsets.only(left: 8),
                                color: Colors.grey.shade100,
                                child: (centre.centerPhoto2Path != null && File(centre.centerPhoto2Path!).existsSync())
                                    ? Image.file(
                                        File(centre.centerPhoto2Path!),
                                        fit: BoxFit.cover,
                                      )
                                    : const Center(
                                        child: Text("Aucune photo", style: TextStyle(color: Colors.grey)),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDetailTile("Collecteur", centre.collectorName, Icons.person),
                  _buildDetailTile("Date de Collecte", centre.collectionDate, Icons.calendar_today),
                  _buildDetailTile("Localisation", "Quartier: ${centre.neighborhood}", Icons.place),
                  _buildDetailTile("GPS", "Lat: ${centre.gpsLatitude.toStringAsFixed(6)}\nLng: ${centre.gpsLongitude.toStringAsFixed(6)}\nAlt: ${centre.gpsAltitude.toStringAsFixed(1)} m\nPrécision: ${centre.gpsPrecision.toStringAsFixed(1)} m", Icons.gps_fixed),
                  _buildDetailTile("Accès Routier Praticable", centre.accessRoadsPracticable, Icons.navigation),
                  _buildDetailTile("Type de bâtiment", centre.buildingType, Icons.apartment),
                  _buildDetailTile("Salles et Bureaux", "Salles: ${centre.roomCount} | Bureaux par salle: ${centre.officeCountPerRoom}", Icons.meeting_room),
                  _buildDetailTile("Superficie", "${centre.approximateArea} m²", Icons.aspect_ratio),
                  _buildDetailTile("Capacité d'accueil", "${centre.seatingCapacity} places assises", Icons.airline_seat_recline_normal),
                  _buildDetailTile("Sécurisation du local", "Ouvertures sécurisées: ${centre.secureOpenings}\nGardien / Vigile: ${centre.guardSecurity}\nGardé la nuit: ${centre.keepEquipmentAtNight}", Icons.security),
                  _buildDetailTile("Commodités", "Espace Extérieur: ${centre.outdoorSpaceAvailable}\nSanitaires: ${centre.toiletsAvailable}\nÉlectricité (SONABEL): ${centre.electricitySonabel}\nRESINA: ${centre.resinaInterconnected}", Icons.checklist),
                  
                  const SizedBox(height: 10),
                  const Text("Débits Internet Mesurés (Mbps)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E3A8A))),
                  const Divider(),
                  _buildNetworkDetail("MOOV", centre.internetMoovDown, centre.internetMoovUp),
                  _buildNetworkDetail("ORANGE", centre.internetOrangeDown, centre.internetOrangeUp),
                  _buildNetworkDetail("TÉLÉCEL", centre.internetTelecelDown, centre.internetTelecelUp),
                  
                  const SizedBox(height: 20),
                  _buildDetailTile("Groupes spécifiques présents", centre.specificGroups.isEmpty ? "Néant" : centre.specificGroups.join(', '), Icons.groups),
                  _buildDetailTile("Langues locales dominantes", centre.dominantLocalLanguages, Icons.translate),
                  _buildDetailTile("Observations", centre.specialObservations, Icons.notes),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailTile(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF1E3A8A).withValues(alpha: 0.7), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNetworkDetail(String operator, double? down, double? up) {
    final hasData = down != null || up != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            operator,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 2),
          if (hasData) ...[
            Text(
              "↓ Descendant : ${down?.toStringAsFixed(1) ?? '-'} Mbps",
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
            Text(
              "↑ Montant : ${up?.toStringAsFixed(1) ?? '-'} Mbps",
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ] else
            const Text(
              "Non mesuré",
              style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final totalCount = controller.localCentres.length;
        final syncedCount = controller.localCentres.where((e) => e.isSynced).length;
        final unsyncedCount = totalCount - syncedCount;

        return Column(
          children: [
            // Dashboard Summary
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildSummaryCard("Total", "$totalCount", Colors.blue, Icons.folder_open),
                      const SizedBox(width: 10),
                      _buildSummaryCard("Synchronisés", "$syncedCount", Colors.green, Icons.cloud_done_outlined),
                      const SizedBox(width: 10),
                      _buildSummaryCard("En attente", "$unsyncedCount", Colors.amber, Icons.cloud_upload_outlined),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: controller.isSyncing
                        ? null
                        : () async {
                            final result = await controller.syncCentresWithServer();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(result['message'] as String),
                                  backgroundColor: result['success'] as bool ? Colors.green : Colors.redAccent,
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                            }
                          },
                    icon: controller.isSyncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.sync),
                    label: Text(controller.isSyncing ? "Synchronisation en cours..." : "Lancer la synchronisation API"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                  ),
                  if (controller.isSyncing || controller.syncMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Text(
                        controller.syncMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: controller.isSyncing ? Colors.black87 : Colors.blueGrey,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // List of centers
            Expanded(
              child: controller.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : totalCount == 0
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.folder_off_outlined, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text("Aucun centre enregistré pour le moment.", style: TextStyle(color: Colors.grey, fontSize: 16)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: totalCount,
                          itemBuilder: (context, index) {
                            final centre = controller.localCentres[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                                border: Border.all(
                                  color: centre.isSynced
                                      ? Colors.green.withOpacity(0.15)
                                      : Colors.amber.withOpacity(0.15),
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: (centre.isSynced ? Colors.green : Colors.amber).withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.business,
                                    color: centre.isSynced ? Colors.green : Colors.amber,
                                  ),
                                ),
                                title: Text(
                                  centre.centerName,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E3A8A)),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text("Date: ${centre.collectionDate} | Collecteur: ${centre.collectorName}", style: const TextStyle(fontSize: 12)),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.place, size: 12, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            "Quartier/Secteur: ${centre.neighborhood}",
                                            style: const TextStyle(fontSize: 12, overflow: TextOverflow.ellipsis),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!centre.isSynced)
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                                        onPressed: () {
                                          controller.loadCentreForEditing(centre);
                                          onEdit();
                                        },
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                      onPressed: () => _showDeleteConfirmation(context, centre),
                                    ),
                                    const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                  ],
                                ),
                                onTap: () => _showDetailsBottomSheet(context, centre),
                              ),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 20),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, File imageFile) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(10),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              InteractiveViewer(
                panEnabled: true,
                boundaryMargin: const EdgeInsets.all(20),
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.file(imageFile, fit: BoxFit.contain),
              ),
              Positioned(
                top: -15,
                right: -15,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
