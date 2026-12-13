import '../data/auth_service.dart';
import '../data/catalog_repository.dart';
import '../data/damage_repository.dart';
import '../data/item_repository.dart';
import '../data/loan_repository.dart';

/// Single place that holds the app's services.
/// Each field is created on first use, after Firebase.initializeApp().
class Services {
  Services._();

  static final AuthService auth = AuthService();
  static final ItemRepository items = ItemRepository();
  static final CatalogRepository catalog = CatalogRepository();
  static final LoanRepository loans = LoanRepository();
  static final DamageRepository damage = DamageRepository();
}
