import '../core/constants/app_images.dart';
import '../models/active_order_item.dart';
import '../models/category_item.dart';
import '../models/channel_story.dart';
import '../models/donation_item.dart';
import '../models/foundation_item.dart';
import '../models/feed_video_item.dart';
import '../models/fundraiser.dart';
import '../models/impact_history_item.dart';
import '../models/impact_stats.dart';
import '../models/notification_item.dart';

/// Данные приложения, полностью соответствующие приложенным макетам Ulush.
abstract final class MockData {
  /// Город в шапке.
  static const String currentCity = 'Бишкек';

  // --- Сборы ---
  static const List<CategoryItem> fundraiserCategories = [
    CategoryItem(id: 'food', title: 'Еда'),
    CategoryItem(id: 'warmth', title: 'Тепло'),
    CategoryItem(id: 'school', title: 'Школа'),
    CategoryItem(id: 'toys', title: 'Игрушки'),
    CategoryItem(id: 'medical', title: 'Лечение'),
    CategoryItem(id: 'other', title: 'Другое'),
  ];

  static const List<Fundraiser> fundraisers = [
    Fundraiser(
      id: 'fundraiser_food_home',
      categoryId: 'food',
      badge: 'ПРОДУКТЫ',
      isUrgent: false,
      title: 'Продукты для детского дома №2',
      subtitle: 'Токмок · 24 ребёнка · осталось 5 дней',
      imagePath: AppImages.kitFood,
      collectedAmount: 14200,
      targetAmount: 20000,
      foundationName: 'Умут',
      foundationInitial: 'У',
      deadline: '5 дн.',
      donorCount: 38,
      reportCount: 31,
      budget: [
        FundraiserBudgetItem(title: 'Крупы и макароны', amount: 6200),
        FundraiserBudgetItem(title: 'Масло, сахар, мука', amount: 3100),
        FundraiserBudgetItem(title: 'Овощи и фрукты', amount: 6700),
        FundraiserBudgetItem(title: 'Молочные продукты', amount: 4000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает и везёт в детдом',
        'Видео на YouTube + пуш вам',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_gulsara',
      categoryId: 'medical',
      badge: 'ЛЕЧЕНИЕ · 6 ДНЕЙ',
      isUrgent: true,
      title: 'Операция для Гульсары, 71 год',
      subtitle: 'Бишкек · осталось 6 дней',
      imagePath: AppImages.bannerGulsara,
      collectedAmount: 64200,
      targetAmount: 100000,
      foundationName: 'Умут',
      foundationInitial: 'У',
      deadline: '6 дн.',
      donorCount: 114,
      reportCount: 3,
      budget: [
        FundraiserBudgetItem(title: 'Операция и лечение', amount: 75000),
        FundraiserBudgetItem(title: 'Лекарства', amount: 15000),
        FundraiserBudgetItem(title: 'Восстановление', amount: 10000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд оплачивает операцию и лечение',
        'Видеоотчёт и новости о восстановлении',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_school_home',
      categoryId: 'school',
      badge: 'ШКОЛА',
      isUrgent: false,
      title: 'Школьные принадлежности для 18 ребят',
      subtitle: 'Дом «Балаалык» · осталось 15 дней',
      imagePath: AppImages.kitSchool,
      collectedAmount: 3400,
      targetAmount: 15000,
      foundationName: 'Балаалык',
      foundationInitial: 'Б',
      deadline: '15 дн.',
      donorCount: 12,
      reportCount: 0,
      budget: [
        FundraiserBudgetItem(title: 'Рюкзаки и пеналы', amount: 6200),
        FundraiserBudgetItem(title: 'Тетради и бумага', amount: 4100),
        FundraiserBudgetItem(title: 'Канцелярия', amount: 4700),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает школьные наборы',
        'Передача детям и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_warm_clothes',
      categoryId: 'warmth',
      badge: 'ТЕПЛО',
      isUrgent: false,
      title: 'Тёплая одежда для малышей',
      subtitle: 'Дом «Балаалык» · осталось 12 дней',
      imagePath: AppImages.kitJoy,
      collectedAmount: 8900,
      targetAmount: 25000,
      foundationName: 'Балаалык',
      foundationInitial: 'Б',
      deadline: '12 дн.',
      donorCount: 24,
      reportCount: 0,
      budget: [
        FundraiserBudgetItem(title: 'Зимние куртки', amount: 12000),
        FundraiserBudgetItem(title: 'Шапки и шарфы', amount: 5000),
        FundraiserBudgetItem(title: 'Тёплая обувь', amount: 8000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд выбирает размеры и закупает одежду',
        'Доставка детям и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_toys_books',
      categoryId: 'toys',
      badge: 'ДЕТЯМ',
      isUrgent: false,
      title: 'Игрушки и книги для 30 детей',
      subtitle: 'Дом «Умут» · осталось 10 дней',
      imagePath: AppImages.notifKids,
      collectedAmount: 2100,
      targetAmount: 10000,
      foundationName: 'Умут',
      foundationInitial: 'У',
      deadline: '10 дн.',
      donorCount: 9,
      reportCount: 0,
      budget: [
        FundraiserBudgetItem(title: 'Книги и раскраски', amount: 3500),
        FundraiserBudgetItem(title: 'Развивающие игры', amount: 4200),
        FundraiserBudgetItem(title: 'Наборы для творчества', amount: 2300),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает книги и игрушки',
        'Передача детям и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_hygiene',
      categoryId: 'other',
      badge: 'ЗАБОТА',
      isUrgent: false,
      title: 'Продукты и уголь для приюта «Закат»',
      subtitle: 'Бишкек · осталось 9 дней',
      imagePath: AppImages.kitJoy,
      collectedAmount: 9000,
      targetAmount: 18000,
      foundationName: 'Кайрымдуулук',
      foundationInitial: 'К',
      deadline: '9 дн.',
      donorCount: 31,
      reportCount: 0,
      budget: [
        FundraiserBudgetItem(title: 'Продукты', amount: 6000),
        FundraiserBudgetItem(title: 'Уголь', amount: 9000),
        FundraiserBudgetItem(title: 'Доставка', amount: 3000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает продукты и уголь',
        'Доставка в приют и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_hot_meals',
      categoryId: 'food',
      badge: 'ПИТАНИЕ',
      isUrgent: false,
      title: 'Горячее питание для школьников',
      subtitle: 'Интернат №4 · осталось 20 дней',
      imagePath: AppImages.catFood,
      collectedAmount: 31000,
      targetAmount: 36000,
      foundationName: 'Сайкал',
      foundationInitial: 'С',
      deadline: '20 дн.',
      donorCount: 67,
      reportCount: 2,
      budget: [
        FundraiserBudgetItem(title: 'Продукты на месяц', amount: 29000),
        FundraiserBudgetItem(title: 'Доставка и хранение', amount: 7000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает продукты на месяц',
        'Фото- и видеоотчёт о доставке',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_family_meals',
      categoryId: 'food',
      badge: 'ПИТАНИЕ',
      isUrgent: false,
      title: 'Питание для семей с детьми',
      subtitle: 'Ош · осталось 14 дней',
      imagePath: AppImages.kitFood,
      collectedAmount: 8600,
      targetAmount: 24000,
      foundationName: 'Сайкал',
      foundationInitial: 'С',
      deadline: '14 дн.',
      donorCount: 26,
      reportCount: 2,
      budget: [
        FundraiserBudgetItem(title: 'Крупы и макароны', amount: 9000),
        FundraiserBudgetItem(title: 'Овощи и фрукты', amount: 8000),
        FundraiserBudgetItem(title: 'Молочные наборы', amount: 7000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает продукты для семей',
        'Передача наборов и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_warm_blankets',
      categoryId: 'warmth',
      badge: 'ТЕПЛО',
      isUrgent: false,
      title: 'Тёплые одеяла для семей',
      subtitle: 'Нарын · осталось 18 дней',
      imagePath: AppImages.kitJoy,
      collectedAmount: 7200,
      targetAmount: 20000,
      foundationName: 'Ак-Жол',
      foundationInitial: 'А',
      deadline: '18 дн.',
      donorCount: 19,
      reportCount: 1,
      budget: [
        FundraiserBudgetItem(title: 'Тёплые одеяла', amount: 14000),
        FundraiserBudgetItem(title: 'Постельное бельё', amount: 4000),
        FundraiserBudgetItem(title: 'Доставка', amount: 2000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает одеяла и бельё',
        'Доставка семьям и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_school_books',
      categoryId: 'school',
      badge: 'ШКОЛА',
      isUrgent: false,
      title: 'Учебники для сельской школы',
      subtitle: 'Чуйская область · осталось 21 день',
      imagePath: AppImages.catStationery,
      collectedAmount: 5400,
      targetAmount: 16000,
      foundationName: 'Балаалык',
      foundationInitial: 'Б',
      deadline: '21 дн.',
      donorCount: 17,
      reportCount: 0,
      budget: [
        FundraiserBudgetItem(title: 'Учебники', amount: 10000),
        FundraiserBudgetItem(title: 'Тетради и ручки', amount: 4000),
        FundraiserBudgetItem(title: 'Доставка', amount: 2000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд закупает учебные материалы',
        'Передача школе и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_educational_toys',
      categoryId: 'toys',
      badge: 'ДЕТЯМ',
      isUrgent: false,
      title: 'Развивающие игры для малышей',
      subtitle: 'Бишкек · осталось 11 дней',
      imagePath: AppImages.catToys,
      collectedAmount: 3800,
      targetAmount: 12000,
      foundationName: 'Умут',
      foundationInitial: 'У',
      deadline: '11 дн.',
      donorCount: 14,
      reportCount: 0,
      budget: [
        FundraiserBudgetItem(title: 'Настольные игры', amount: 5000),
        FundraiserBudgetItem(title: 'Конструкторы', amount: 4500),
        FundraiserBudgetItem(title: 'Наборы для рисования', amount: 2500),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд выбирает и закупает игры',
        'Передача детям и видеоотчёт',
      ],
    ),
    Fundraiser(
      id: 'fundraiser_family_hygiene',
      categoryId: 'other',
      badge: 'ЗАБОТА',
      isUrgent: false,
      title: 'Гигиенические наборы для семей',
      subtitle: 'Каракол · осталось 16 дней',
      imagePath: AppImages.notifGift,
      collectedAmount: 6300,
      targetAmount: 18000,
      foundationName: 'Кайрымдуулук',
      foundationInitial: 'К',
      deadline: '16 дн.',
      donorCount: 22,
      reportCount: 0,
      budget: [
        FundraiserBudgetItem(title: 'Средства гигиены', amount: 9000),
        FundraiserBudgetItem(title: 'Полотенца', amount: 5000),
        FundraiserBudgetItem(title: 'Доставка', amount: 4000),
      ],
      nextSteps: [
        'Собираем деньги — вы здесь',
        'Фонд собирает наборы',
        'Передача семьям и видеоотчёт',
      ],
    ),
  ];

  static const List<FoundationItem> foundations = [
    FoundationItem(
      name: 'Умут',
      initial: 'У',
      reportCount: 31,
      activeCampaignCount: 4,
      colorValue: 0xFF1F7C54,
    ),
    FoundationItem(
      name: 'Балаалык',
      initial: 'Б',
      reportCount: 24,
      activeCampaignCount: 3,
      colorValue: 0xFF1F7C54,
    ),
    FoundationItem(
      name: 'Кайрымдуулук',
      initial: 'К',
      reportCount: 17,
      activeCampaignCount: 2,
      colorValue: 0xFF3D3231,
    ),
    FoundationItem(
      name: 'Ак-Жол',
      initial: 'А',
      reportCount: 9,
      activeCampaignCount: 1,
      colorValue: 0xFF1F7C54,
    ),
    FoundationItem(
      name: 'Сайкал',
      initial: 'С',
      reportCount: 12,
      activeCampaignCount: 2,
      colorValue: 0xFF1F7C54,
    ),
  ];

  // --- Список уведомлений ---
  static const List<NotificationItem> notifications = [
    NotificationItem(
      id: 'notif_1',
      title: 'Видеоотчёт готов: продукты для детского дома №2',
      subtitle: 'Фонд «Умут» · 12 мин назад',
      imagePath: AppImages.notifKids,
      isUnread: true,
      isHighlighted: true,
      hasVideoAction: true,
      videoActionText: 'Смотреть видео',
      section: NotificationSection.newSection,
    ),
    NotificationItem(
      id: 'notif_2',
      title: 'Сбор закрыт: школьные принадлежности',
      subtitle: 'Собрали 15 000 сом · фонд закупает · 3 ч назад',
      imagePath: AppImages.kitSchool,
      isUnread: true,
      isHighlighted: false,
      hasVideoAction: false,
      section: NotificationSection.newSection,
    ),
    NotificationItem(
      id: 'notif_3',
      title: 'Платёж 300 сом получен',
      subtitle: 'Продукты для детского дома №2 · чек в «Моих '
          'пожертвованиях» · вчера',
      imagePath: AppImages.kitFood,
      isUnread: false,
      isHighlighted: false,
      hasVideoAction: false,
      section: NotificationSection.newSection,
    ),
    NotificationItem(
      id: 'notif_4',
      title: 'Сбор для Гульсары собрал 64%',
      subtitle: 'Осталось 35 800 сом · 2 дня назад',
      imagePath: AppImages.bannerGulsara,
      isUnread: false,
      isHighlighted: false,
      isEarlierStyle: true,
      hasVideoAction: false,
      section: NotificationSection.earlierSection,
    ),
  ];

  // --- Global Feed: Истории / Каналы ---
  static const List<ChannelStory> feedStories = [
    ChannelStory(
      id: 'story_home2',
      title: 'Home №2',
      imagePath: AppImages.notifKids,
      hasUnseenStory: true,
    ),
    ChannelStory(
      id: 'story_gulsara',
      title: 'Gulsara',
      imagePath: AppImages.bannerGulsara,
      hasUnseenStory: true,
    ),
    ChannelStory(
      id: 'story_toyday',
      title: 'Toy Day',
      imagePath: AppImages.catToys,
      hasUnseenStory: true,
    ),
    ChannelStory(
      id: 'story_osh',
      title: 'Osh',
      imagePath: AppImages.notifFund,
      hasUnseenStory: false,
    ),
    ChannelStory(
      id: 'story_seniors',
      title: 'Seniors',
      imagePath: AppImages.notifElderly,
      hasUnseenStory: false,
    ),
  ];

  // --- Global Feed: Видео-отчеты ленты ---
  static const List<FeedVideoItem> feedVideos = [
    FeedVideoItem(
      id: 'feed_kids',
      channelId: 'story_home2',
      tag: 'Продукты для детского дома №2',
      duration: '2:14',
      videoThumbnail: AppImages.notifKids,
      authorName: 'Фонд «Умут»',
      description: 'Продукты доставлены в детский дом №2. '
          'Смотрите, как это было.',
      receiptAmount: '19 850',
      reportTitle: 'Продукты для детского дома №2',
      campaignTotalText: '20 000 сом',
      participantCount: 52,
      foundationName: 'Умут',
      receiptBreakdown: [
        ReceiptLineItem(title: 'Продукты', cost: '7 350 сом'),
        ReceiptLineItem(
          title: 'Молочные продукты',
          cost: '5 200 сом',
        ),
        ReceiptLineItem(
            title: 'Товары первой необходимости', cost: '3 100 сом'),
        ReceiptLineItem(title: 'Овощи и фрукты', cost: '2 000 сом'),
        ReceiptLineItem(title: 'Детское питание', cost: '1 200 сом'),
        ReceiptLineItem(title: 'Чай и печенье', cost: '700 сом'),
        ReceiptLineItem(title: 'Упаковка и доставка', cost: '300 сом'),
      ],
      likesCount: 142,
    ),
    FeedVideoItem(
      id: 'feed_aisha',
      channelId: 'story_seniors',
      tag: 'Тёплая зима',
      duration: '1:05',
      videoThumbnail: AppImages.notifElderly,
      authorName: 'Фонд «Умут»',
      description: 'Тёплые вещи и набор доставлены пожилым людям.',
      receiptAmount: '2 500',
      reportTitle: 'Тёплая зима',
      campaignTotalText: '2 500 сом',
      participantCount: 1,
      foundationName: 'Умут',
      receiptBreakdown: [
        ReceiptLineItem(title: 'Тёплое шерстяное одеяло', cost: '1 100 сом'),
        ReceiptLineItem(title: 'Шерстяные носки и шарф', cost: '550 сом'),
        ReceiptLineItem(title: 'Электрический чайник', cost: '600 сом'),
        ReceiptLineItem(
          title: 'Травяной чай и варенье',
          cost: '250 сом',
        ),
      ],
      likesCount: 98,
    ),
  ];

  static const List<DonationItem> donations = [
    DonationItem(
      id: 'donation_food',
      title: 'Продукты для д/д №2',
      amount: '309 сом',
      imagePath: AppImages.kitFood,
      status: DonationStatus.videoReady,
      videoId: 'feed_kids',
    ),
    DonationItem(
      id: 'donation_school',
      title: 'Школьные принадлежности',
      amount: '500 сом',
      imagePath: AppImages.kitSchool,
      status: DonationStatus.waitingForVideo,
      fundraiserId: 'fundraiser_school_home',
    ),
    DonationItem(
      id: 'donation_gulsara',
      title: 'Операция для Гульсары',
      amount: '600 сом',
      imagePath: AppImages.bannerGulsara,
      status: DonationStatus.fundraiserInProgress,
      fundraiserId: 'fundraiser_gulsara',
    ),
    DonationItem(
      id: 'donation_winter',
      title: 'Тёплая зима',
      amount: '241 сом',
      imagePath: AppImages.kitJoy,
      status: DonationStatus.videoReady,
      videoId: 'feed_aisha',
    ),
  ];

  // --- My Impact: Сводные показатели пользователя ---
  static const ImpactStats impactStats = ImpactStats(
    peopleHelped: 23,
    sinceMonth: 'March',
    donatedAmount: 12450,
    kitsDelivered: 6,
    videosWatched: 5,
    beneficiaryAvatars: [
      AppImages.notifKids,
      AppImages.bannerGulsara,
      AppImages.catToys,
    ],
  );

  // --- My Impact: Активные заказы ---
  static const List<ActiveOrderItem> activeOrders = [
    ActiveOrderItem(
      id: 'order_food',
      title: 'Family Food Kit',
      subtitle: 'Kind Hearts Home №2 · 1,800 сом',
      imagePath: AppImages.kitFood,
      completedSteps: 2,
      totalSteps: 4,
      isDelivered: false,
      statusText: 'In WhatsApp',
      actionType: OrderActionType.inWhatsApp,
    ),
    ActiveOrderItem(
      id: 'order_school',
      title: 'School Start Kit',
      subtitle: 'Kind Hearts Home №2 · 950 сом',
      imagePath: AppImages.kitSchool,
      completedSteps: 4,
      totalSteps: 4,
      isDelivered: true,
      statusText: 'Delivered',
      actionType: OrderActionType.watchVideo,
      linkedVideoId: 'feed_kids',
    ),
  ];

  // --- My Impact: История доставок ---
  static const List<ImpactHistoryItem> impactHistory = [
    ImpactHistoryItem(
      id: 'history_joy',
      title: 'Joy Day Kit',
      dateAndStatus: 'Oct 2 · Delivered',
      priceText: '1,200 сом',
      imagePath: AppImages.kitJoy,
      description: 'Набор с продуктами и сладостями передан детям в доме '
          '«Добрые сердца» №2.',
      recipient: 'Дом «Добрые сердца» №2',
    ),
    ImpactHistoryItem(
      id: 'history_school',
      title: 'School Start Kit',
      dateAndStatus: 'Sep 18 · Delivered',
      priceText: '950 сом',
      imagePath: AppImages.kitSchool,
      description: 'Школьный набор с рюкзаком и канцелярскими принадлежностями '
          'помог подготовиться к новому учебному году.',
      recipient: 'Дом «Добрые сердца» №2',
    ),
    ImpactHistoryItem(
      id: 'history_winter',
      title: 'Winter Warmth Kit',
      dateAndStatus: 'Aug 30 · Delivered',
      priceText: '2,500 сом',
      imagePath: AppImages.notifElderly,
      description:
          'Тёплое одеяло, шарф и продукты доставлены жителям дома для пожилых.',
      recipient: 'Дом для пожилых «Закат»',
    ),
  ];
}
