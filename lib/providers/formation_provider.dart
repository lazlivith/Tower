import 'package:flutter/foundation.dart';
import '../data/models/formation_model.dart';
import '../data/repositories/formation_repository.dart';

class FormationProvider extends ChangeNotifier {
  final FormationRepository _repository = FormationRepository();

  List<Formation> _allFormations = [];
  List<Formation> formations = [];
  
  // Filtrage
  List<String> categories = ['Toutes'];
  String selectedCategory = 'Toutes';
  String _searchQuery = '';

  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 6;

  bool isLoading = false;
  String? error;

  Future<void> fetchFormations() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _allFormations = await _repository.getFormations();
      _extractCategories();
      _applyFilter();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _extractCategories() {
    final Set<String> allCompetences = {};
    for (var f in _allFormations) {
      allCompetences.addAll(f.competences);
    }
    categories = ['Toutes', ...allCompetences.toList()..sort()];
  }

  void filterFormations(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _applyFilter();
  }

  void filterByCategory(String category) {
    selectedCategory = category;
    _currentPage = 1;
    _applyFilter();
  }

  void _applyFilter() {
    formations = _allFormations.where((f) {
      final matchesSearch = _searchQuery.isEmpty ||
          f.titre.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          f.description.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategory = selectedCategory == 'Toutes' ||
          f.competences.contains(selectedCategory);

      return matchesSearch && matchesCategory;
    }).toList();
    notifyListeners();
  }

  // --- Logique de Pagination ---

  List<Formation> get paginatedFormations {
    if (formations.isEmpty) return [];
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = startIndex + _itemsPerPage;
    if (startIndex >= formations.length) return [];
    return formations.sublist(startIndex, endIndex > formations.length ? formations.length : endIndex);
  }

  int get totalPages => (formations.length / _itemsPerPage).ceil();
  int get currentPage => _currentPage;

  void goToPage(int page) {
    if (page >= 1 && page <= totalPages) {
      _currentPage = page;
      notifyListeners();
    }
  }
}