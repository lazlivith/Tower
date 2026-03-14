import '../data/models/projet_model.dart';
import 'package:flutter/foundation.dart'; // Assure-toi que cette importation est présente
import '../ui/widgets/common/project_repository.dart'; // Correction du chemin vers le fichier existant

class PortfolioProvider extends ChangeNotifier {
  final ProjectRepository _repository = ProjectRepository();

  List<Projet> _allProjects = [];
  List<Projet> projects = [];
  List<String> categories = ['Tous'];
  String selectedCategory = 'Tous';
  String _statusFilter = 'all'; // 'all', 'realises', 'en_cours'
  bool isLoading = false;
  String? error;

  Future<void> fetchProjects() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _allProjects = await _repository.getAllProjects();
      final allCategories = _allProjects.map((p) => p.categorie).toSet().toList();
      categories = ['Tous', ...allCategories];
      _applyFilter();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void filterByCategory(String category) {
    selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  void filterByStatus(String? status) {
    if (status == null) return;
    _statusFilter = status;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    projects = _allProjects.where((p) {
      final matchesCategory = selectedCategory == 'Tous' || p.categorie == selectedCategory;
      
      bool matchesStatus = true;
      if (_statusFilter == 'realises') {
        matchesStatus = p.estTermine;
      } else if (_statusFilter == 'en_cours') {
        matchesStatus = !p.estTermine;
      }
      
      return matchesCategory && matchesStatus;
    }).toList();
  }
}