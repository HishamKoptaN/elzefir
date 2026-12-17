import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/product_model.dart';
import 'product_doc_normalizer.dart';

/// يحوّل مستند منتج إلى النموذج، ويعيد `null` إذا كانت بياناته تالفة.
ProductModel? mapProductDoc(
  QueryDocumentSnapshot<Map<String, dynamic>> doc,
) {
  try {
    final data = normalizeProductDoc(doc.data());
    if (data['id'] == null) {
      data['id'] = int.tryParse(doc.id);
    }
    return ProductModel.fromJson(data);
  } catch (_) {
    // مستند واحد تالف لا يجب أن يُفقد كل المنتجات.
    return null;
  }
}

/// يحوّل كل المستندات الصالحة ويتخطى التالفة.
List<ProductModel> mapProductDocs(
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
) {
  return [for (final doc in docs) ?mapProductDoc(doc)];
}
