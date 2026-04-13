import 'package:claudsoft_app/shared/models/models.dart';

/// Mock data for categories
class MockCategories {
  static final List<CategoryEntity> categories = [
    const CategoryEntity(
      id: '1',
      name: 'تطوير الويب',
      description: 'دورات تطوير مواقع وتطبيقات الويب',
      coursesCount: 25,
    ),
    const CategoryEntity(
      id: '2',
      name: 'تطوير تطبيقات الموبايل',
      description: 'دورات بناء تطبيقات iOS و Android',
      coursesCount: 18,
    ),
    const CategoryEntity(
      id: '3',
      name: 'علم البيانات والذكاء الاصطناعي',
      description: 'دورات تحليل البيانات والتعلم الآلي',
      coursesCount: 15,
    ),
    const CategoryEntity(
      id: '4',
      name: 'الأمن السيبراني',
      description: 'دورات حماية الأنظمة والشبكات',
      coursesCount: 12,
    ),
    const CategoryEntity(
      id: '5',
      name: 'الحوسبة السحابية',
      description: 'دورات الخدمات السحابية والبنية التحتية',
      coursesCount: 10,
    ),
    const CategoryEntity(
      id: '6',
      name: 'تصميم UI/UX',
      description: 'دورات تصميم واجهات وتجربة المستخدم',
      coursesCount: 8,
    ),
    const CategoryEntity(
      id: '7',
      name: 'إدارة قواعد البيانات',
      description: 'دورات SQL و NoSQL وتحسين الأداء',
      coursesCount: 14,
    ),
    const CategoryEntity(
      id: '8',
      name: 'DevOps وأتمتة العمليات',
      description: 'دورات CI/CD و Docker و Kubernetes',
      coursesCount: 9,
    ),
  ];
}
