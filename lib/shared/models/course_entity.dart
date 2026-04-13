import 'package:equatable/equatable.dart';

/// Course entity
class CourseEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String categoryId;
  final String? categoryName;
  final String? instructorName;
  final double? rating;
  final int? studentsCount;
  final int? lessonsCount;
  final double? price;
  final bool isFree;
  final DateTime? createdAt;
  /// من كتالوج API عند تسجيل دخول الطالب (`is_enrolled`)
  final bool isEnrolled;

  const CourseEntity({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.categoryId,
    this.categoryName,
    this.instructorName,
    this.rating,
    this.studentsCount,
    this.lessonsCount,
    this.price,
    this.isFree = false,
    this.createdAt,
    this.isEnrolled = false,
  });

  factory CourseEntity.fromJson(Map<String, dynamic> json) {
    return CourseEntity(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ??
          json['short_description'] as String? ??
          '',
      imageUrl: json['image_url'] as String? ?? json['image'] as String?,
      categoryId: json['category_id']?.toString() ?? '',
      categoryName: json['category_name'] as String?,
      instructorName: json['instructor_name'] as String?,
      rating: json['rating'] != null
          ? (json['rating'] as num).toDouble()
          : null,
      studentsCount: json['students_count'] as int?,
      lessonsCount: json['lessons_count'] as int?,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      isFree: json['is_free'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      isEnrolled: json['is_enrolled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'category_id': categoryId,
      'category_name': categoryName,
      'instructor_name': instructorName,
      'rating': rating,
      'students_count': studentsCount,
      'lessons_count': lessonsCount,
      'price': price,
      'is_free': isFree,
      'created_at': createdAt?.toIso8601String(),
      'is_enrolled': isEnrolled,
    };
  }

  CourseEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? categoryId,
    String? categoryName,
    String? instructorName,
    double? rating,
    int? studentsCount,
    int? lessonsCount,
    double? price,
    bool? isFree,
    DateTime? createdAt,
    bool? isEnrolled,
  }) {
    return CourseEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      instructorName: instructorName ?? this.instructorName,
      rating: rating ?? this.rating,
      studentsCount: studentsCount ?? this.studentsCount,
      lessonsCount: lessonsCount ?? this.lessonsCount,
      price: price ?? this.price,
      isFree: isFree ?? this.isFree,
      createdAt: createdAt ?? this.createdAt,
      isEnrolled: isEnrolled ?? this.isEnrolled,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    imageUrl,
    categoryId,
    categoryName,
    instructorName,
    rating,
    studentsCount,
    lessonsCount,
    price,
    isFree,
    createdAt,
    isEnrolled,
  ];
}
