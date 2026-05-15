// Course Detail Models

class SubscriptionOption {
  final String id;
  final int months;
  final double price;
  final String priceDisplay;
  final bool isActive;

  SubscriptionOption({
    required this.id,
    required this.months,
    required this.price,
    required this.priceDisplay,
    required this.isActive,
  });

  factory SubscriptionOption.fromJson(Map<String, dynamic> json) {
    return SubscriptionOption(
      id: json['id'] ?? '',
      months: json['months'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      priceDisplay: json['priceDisplay'] ?? '₹${json['price'] ?? 0}',
      isActive: json['isActive'] ?? true,
    );
  }
}

class Coupon {
  final String id;
  final String code;
  final String discountType;
  final double value;
  final String? applicableCourse;
  final String validFrom;
  final String validTill;
  final int usageLimit;
  final int usedCount;
  final int usageLeft;

  Coupon({
    required this.id,
    required this.code,
    required this.discountType,
    required this.value,
    this.applicableCourse,
    required this.validFrom,
    required this.validTill,
    required this.usageLimit,
    required this.usedCount,
    required this.usageLeft,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['_id'] ?? '',
      code: json['code'] ?? '',
      discountType: json['discountType'] ?? 'percent',
      value: (json['value'] ?? 0).toDouble(),
      applicableCourse: json['applicableCourse'],
      validFrom: json['validFrom'] ?? '',
      validTill: json['validTill'] ?? '',
      usageLimit: json['usageLimit'] ?? 0,
      usedCount: json['usedCount'] ?? 0,
      usageLeft: json['usageLeft'] ?? 0,
    );
  }

  String get displayText {
    if (discountType == 'percent') {
      return '${value.toInt()}% OFF';
    } else {
      return '₹${value.toInt()} OFF';
    }
  }
}

class ActivePurchase {
  final String purchaseId;
  final String startAt;
  final String endAt;
  final String? optionId;

  ActivePurchase({
    required this.purchaseId,
    required this.startAt,
    required this.endAt,
    this.optionId,
  });

  factory ActivePurchase.fromJson(Map<String, dynamic> json) {
    return ActivePurchase(
      purchaseId: json['purchaseId'] ?? json['_id'] ?? '',
      startAt: json['startAt'] ?? '',
      endAt: json['endAt'] ?? '',
      optionId: json['optionId'],
    );
  }

  String get formattedStartDate {
    try {
      final date = DateTime.parse(startAt);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return startAt;
    }
  }

  String get formattedEndDate {
    try {
      final date = DateTime.parse(endAt);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return endAt;
    }
  }

  int get remainingDays {
    try {
      final end = DateTime.parse(endAt);
      final now = DateTime.now();
      // Normalize both dates to midnight (start of day) for consistent calculation
      final endDate = DateTime(end.year, end.month, end.day);
      final nowDate = DateTime(now.year, now.month, now.day);
      return endDate.difference(nowDate).inDays;
    } catch (e) {
      return 0;
    }
  }
}

class CourseAccess {
  final bool hasAccess;
  final ActivePurchase? activePurchase;
  final List<SubscriptionOption> subscriptionOptions;
  final Coupon? defaultCoupon;
  final List<Coupon> availableCoupons;

  CourseAccess({
    required this.hasAccess,
    this.activePurchase,
    required this.subscriptionOptions,
    this.defaultCoupon,
    required this.availableCoupons,
  });

  factory CourseAccess.fromJson(Map<String, dynamic> json) {
    return CourseAccess(
      hasAccess: json['hasAccess'] ?? false,
      activePurchase: json['activePurchase'] != null
          ? ActivePurchase.fromJson(json['activePurchase'])
          : null,
      subscriptionOptions: (json['subscriptionOptions'] as List<dynamic>?)
          ?.map((e) => SubscriptionOption.fromJson(e))
          .toList() ??
          [],
      defaultCoupon: json['defaultCoupon'] != null
          ? Coupon.fromJson(json['defaultCoupon'])
          : null,
      availableCoupons: (json['availableCoupons'] as List<dynamic>?)
          ?.map((e) => Coupon.fromJson(e))
          .toList() ??
          [],
    );
  }
}

class CourseDetail {
  final String id;
  final String title;
  final String? bannerUrl;
  final String description;
  final List<SubscriptionOption> subscriptions;
  final Coupon? defaultCoupon;

  CourseDetail({
    required this.id,
    required this.title,
    this.bannerUrl,
    required this.description,
    required this.subscriptions,
    this.defaultCoupon,
  });

  factory CourseDetail.fromJson(Map<String, dynamic> json) {
    return CourseDetail(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      bannerUrl: json['bannerUrl'],
      description: json['description'] ?? '',
      subscriptions: (json['subscriptions'] as List<dynamic>?)
          ?.map((e) => SubscriptionOption.fromJson(e))
          .toList() ??
          [],
      defaultCoupon: json['defaultCoupon'] != null
          ? Coupon.fromJson(json['defaultCoupon'])
          : null,
    );
  }
}

class Test {
  final String testId;
  final String title;
  final bool isFree;
  final bool hasAccess;
  final int totalQuestions;
  final int duration;
  final String? category;

  Test({
    required this.testId,
    required this.title,
    required this.isFree,
    required this.hasAccess,
    this.totalQuestions = 0,
    this.duration = 0,
    this.category,
  });

  factory Test.fromJson(Map<String, dynamic> json) {
    return Test(
      testId: json['testId'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      isFree: json['isFree'] ?? false,
      hasAccess: json['hasAccess'] ?? false,
      totalQuestions: json['totalQuestions'] ?? 0,
      duration: json['duration'] ?? 0,
      category: json['category'],
    );
  }
}

class CourseTab {
  final String id;
  final String title;
  final String content;
  final int order;

  CourseTab({
    required this.id,
    required this.title,
    required this.content,
    required this.order,
  });

  factory CourseTab.fromJson(Map<String, dynamic> json) {
    return CourseTab(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      order: json['order'] ?? 0,
    );
  }
}

class CourseTests {
  final String courseId;
  final String courseTitle;
  final List<Test> tests;
  final String? customText;
  final List<CourseTab> tabsForCourse;

  CourseTests({
    required this.courseId,
    required this.courseTitle,
    required this.tests,
    this.customText,
    required this.tabsForCourse,
  });

  factory CourseTests.fromJson(Map<String, dynamic> json) {
    return CourseTests(
      courseId: json['courseId'] ?? '',
      courseTitle: json['courseTitle'] ?? '',
      tests: (json['tests'] as List<dynamic>?)
          ?.map((e) => Test.fromJson(e))
          .toList() ??
          [],
      customText: json['customText'],
      tabsForCourse: (json['tabsForCourse'] as List<dynamic>?)
          ?.map((e) => CourseTab.fromJson(e))
          .toList() ??
          [],
    );
  }
}

class CouponValidation {
  final bool ok;
  final Coupon? coupon;
  final double discountAmount;
  final double finalAmount;
  final String? message;

  CouponValidation({
    required this.ok,
    this.coupon,
    required this.discountAmount,
    required this.finalAmount,
    this.message,
  });

  factory CouponValidation.fromJson(Map<String, dynamic> json) {
    return CouponValidation(
      ok: json['ok'] ?? false,
      coupon: json['coupon'] != null ? Coupon.fromJson(json['coupon']) : null,
      discountAmount: (json['discountAmount'] ?? 0).toDouble(),
      finalAmount: (json['finalAmount'] ?? 0).toDouble(),
      message: json['message'],
    );
  }
}

class OrderPayload {
  final String purchaseId;
  final double amount;
  final String currency;
  final String orderId;
  final bool activated;

  OrderPayload({
    required this.purchaseId,
    required this.amount,
    required this.currency,
    required this.orderId,
    required this.activated,
  });

  factory OrderPayload.fromJson(Map<String, dynamic> json) {
    return OrderPayload(
      purchaseId: json['purchaseId'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'INR',
      orderId: json['orderPayload']?['order']?['id'] ?? '',
      activated: json['activated'] ?? false,
    );
  }
}
