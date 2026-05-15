// Home Data Models

class Banner {
  final String id;
  final String title;
  final String imageUrl;
  final String link;
  final int priority;

  Banner({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.link,
    required this.priority,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      link: json['link'] ?? '',
      priority: json['priority'] ?? 0,
    );
  }
}

class Course {
  final String id;
  final String title;
  final String shortDescription;
  final double priceBase;
  final double priceOffer;
  final int purchaseCount;
  final String createdAt;
  final String? thumbnailUrl;
  final CourseMeta? meta;
  final int totalTests;

  Course({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.priceBase,
    required this.priceOffer,
    required this.purchaseCount,
    required this.createdAt,
    this.thumbnailUrl,
    this.meta,
    this.totalTests = 0,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      shortDescription: json['shortDescription'] ?? '',
      priceBase: (json['priceBase'] ?? 0).toDouble(),
      priceOffer: (json['priceOffer'] ?? 0).toDouble(),
      purchaseCount: json['purchaseCount'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      thumbnailUrl: json['bannerUrl'],
      meta: json['meta'] != null ? CourseMeta.fromJson(json['meta']) : null,
      totalTests: json['totalTests'] ?? 0,
    );
  }

  int get discount {
    if (priceBase <= 0) return 0;
    return (((priceBase - priceOffer) / priceBase) * 100).round();
  }
}

class CourseMeta {
  final bool featured;
  final int priority;

  CourseMeta({
    required this.featured,
    required this.priority,
  });

  factory CourseMeta.fromJson(Map<String, dynamic> json) {
    return CourseMeta(
      featured: json['featured'] ?? false,
      priority: json['priority'] ?? 0,
    );
  }
}

class HomeCategory {
  final String id;
  final String name;
  final String slug;
  final int order;
  final List<Course> courses;

  HomeCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.order,
    required this.courses,
  });

  factory HomeCategory.fromJson(Map<String, dynamic> json) {
    return HomeCategory(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      order: json['order'] ?? 0,
      courses: (json['courses'] as List<dynamic>?)
              ?.map((e) => Course.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class RecentAttempt {
  final String attemptId;
  final String testId;
  final String testTitle;
  final double score;
  final String submittedAt;
  final String courseId;
  final String courseTitle;
  final int correct;
  final int wrong;
  final int skipped;
  final int totalQuestions;
  final double percentage;

  RecentAttempt({
    required this.attemptId,
    required this.testId,
    required this.testTitle,
    required this.score,
    required this.submittedAt,
    required this.courseId,
    required this.courseTitle,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.totalQuestions,
    required this.percentage,
  });

  factory RecentAttempt.fromJson(Map<String, dynamic> json) {
    return RecentAttempt(
      attemptId: json['attemptId'] ?? '',
      testId: json['testId'] ?? '',
      testTitle: json['testTitle'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
      submittedAt: json['submittedAt'] ?? '',
      courseId: json['courseId'] ?? '',
      courseTitle: json['courseTitle'] ?? '',
      correct: json['correct'] ?? 0,
      wrong: json['wrong'] ?? 0,
      skipped: json['skipped'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }

  // Helper to format submitted date
  String get formattedDate {
    try {
      final date = DateTime.parse(submittedAt);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return submittedAt;
    }
  }
}

class HomeData {
  final bool searchEnabled;
  final List<Banner> banners;
  final List<Course> featuredCourses;
  final List<Course> mostPurchasedCourses;
  final List<HomeCategory> categories;
  final List<RecentAttempt> recentAttempts;

  HomeData({
    required this.searchEnabled,
    required this.banners,
    required this.featuredCourses,
    required this.mostPurchasedCourses,
    required this.categories,
    required this.recentAttempts,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final featuredCoursesList = (json['featuredCourses'] as List<dynamic>?)
        ?.map((e) => Course.fromJson(e))
        .toList() ?? [];
    
    // Sort featured courses by priority (ascending - lower priority number = higher priority)
    featuredCoursesList.sort((a, b) {
      final priorityA = a.meta?.priority ?? 0;
      final priorityB = b.meta?.priority ?? 0;
      return priorityA.compareTo(priorityB);
    });

    return HomeData(
      searchEnabled: json['searchEnabled'] ?? false,
      banners: (json['banners'] as List<dynamic>?)
          ?.map((e) => Banner.fromJson(e))
          .toList() ??
          [],
      featuredCourses: featuredCoursesList,
      mostPurchasedCourses: (json['mostPurchasedCourses'] as List<dynamic>?)
          ?.map((e) => Course.fromJson(e))
          .toList() ??
          [],
      categories: (json['categories'] as List<dynamic>?)
          ?.map((e) => HomeCategory.fromJson(e))
          .toList() ??
          [],
      recentAttempts: (json['recentAttempts'] as List<dynamic>?)
          ?.map((e) => RecentAttempt.fromJson(e))
          .toList() ??
          [],
    );
  }
}
