import '../models/purchase_doc.dart';

abstract class PurchasesEvent {}

class LoadPurchases extends PurchasesEvent {}

class AddPurchaseDoc extends PurchasesEvent {
  final PurchaseDoc doc;
  AddPurchaseDoc(this.doc);
}

class DeletePurchaseDoc extends PurchasesEvent {
  final String id;
  DeletePurchaseDoc(this.id);
}
