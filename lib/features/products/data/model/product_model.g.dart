// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductModel _$ProductModelFromJson(Map<String, dynamic> json) =>
    _ProductModel(
      id: (json['id'] as num?)?.toInt(),
      image: json['image'] as String?,
      name: json['name'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      price: json['price'] as String?,
      priceUnit: json['priceUnit'] as String?,
      settlementTime: (json['settlementTime'] as num?)?.toInt(),
      isFeatured: json['isFeatured'] as bool?,
      isMostRequested: json['isMostRequested'] as bool?,
      available: json['available'] as bool?,
      category: json['category'] == null
          ? null
          : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
      cookingMethods: (json['cookingMethods'] as List<dynamic>?)
          ?.map((e) => CookingMethodModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      availableWeights: (json['availableWeights'] as List<dynamic>?)
          ?.map((e) => (e as num).toDouble())
          .toList(),
    );

Map<String, dynamic> _$ProductModelToJson(_ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'name': instance.name,
      'title': instance.title,
      'description': instance.description,
      'price': instance.price,
      'priceUnit': instance.priceUnit,
      'settlementTime': instance.settlementTime,
      'isFeatured': instance.isFeatured,
      'isMostRequested': instance.isMostRequested,
      'available': instance.available,
      'category': instance.category,
      'cookingMethods': instance.cookingMethods,
      'availableWeights': instance.availableWeights,
    };

_CookingMethodModel _$CookingMethodModelFromJson(Map<String, dynamic> json) =>
    _CookingMethodModel(
      id: (json['id'] as num?)?.toInt(),
      image: json['image'] as String?,
      name: json['name'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      price: json['price'] as String?,
      isDefault: json['isDefault'] as bool?,
      isMostPopular: json['isMostPopular'] as bool?,
    );

Map<String, dynamic> _$CookingMethodModelToJson(_CookingMethodModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'name': instance.name,
      'title': instance.title,
      'description': instance.description,
      'price': instance.price,
      'isDefault': instance.isDefault,
      'isMostPopular': instance.isMostPopular,
    };

_AdditionModel _$AdditionModelFromJson(Map<String, dynamic> json) =>
    _AdditionModel(
      id: (json['id'] as num?)?.toInt(),
      image: json['image'] as String?,
      name: json['name'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      price: json['price'] as String?,
    );

Map<String, dynamic> _$AdditionModelToJson(_AdditionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'name': instance.name,
      'title': instance.title,
      'description': instance.description,
      'price': instance.price,
    };
