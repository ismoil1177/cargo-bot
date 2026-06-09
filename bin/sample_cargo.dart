import 'dart:io' as io;

import 'package:teledart/teledart.dart';
import 'package:teledart/telegram.dart';
import 'package:teledart/model.dart';
final Map<int, String> userLanguages = {};
String getUserLanguage(int chatId) => userLanguages[chatId] ?? 'ru';
bool userExists = false;

// Simple per-user state for collecting data
// Possible values: 'awaiting_name', 'awaiting_phone', 'awaiting_confirmation', 'awaiting_form_name', 'awaiting_form_phone', 'awaiting_form_passport', 'awaiting_form_passport_jsh', 'awaiting_form_address', 'awaiting_product_name', 'awaiting_product_quantity', 'awaiting_product_per_price', 'awaiting_product_total_price'
final Map<int, String> userStates = {};
final Map<int, String> userNames = {};
final Map<int, String> userPhones = {};
final Map<int, String> formNames = {};
final Map<int, String> formPhones = {};
final Map<int, String> formPassports = {};
final Map<int, String> formJshshir = {};
final Map<int, String> formAddresses = {};
final Map<int, String> productNames = {};
final Map<int, String> productQuantities = {};
final Map<int, String> productPerPrices = {};
final Map<int, String> productTotalPrices = {};
// Store message ID for form photo to delete later
final Map<int, int> formPhotoMessageIds = {};
// Localized messages
final Map<String, Map<String, String>> messages = {
  'ru': {
    'take_id': '🆔 Получить код груза',
    'name_ex': '✍️ Введите ваше имя и фамилию\n📄 Пример: Абдуллаев Абдулла',
    'phone_ex': '📞 Введите ваш номер телефона\n📄 Пример: +998777777777',
    'accept_info': '✅ Подтвердить',
    'cancel_info': '🚫 Ваши данные были отменены',
    'confirmation_info': '📰 Вы подтверждаете свои данные❓ \n\n 👤 ФИО: {name}\n📞 Телефон: {phone}',
    'accept': '✅ Подтвердить',
    'cancel': '❌ ОТМЕНИТЬ',
    'full_info': '✅ Ваши данные сохранены\n\n👤 ФИО: {name}\n📞 Номер телефона: {phone}\n🆔 Cargo ID: {cargo_id}',
    'success': 'Поздравляем 🎉\n\nВы успешно прошли регистрацию ✅\nВам был присвоен 🆔 Cargo ID от компании Tez Cargo.\nТеперь вы можете перейти к 🛍 покупке товаров.',
'my_info': '''
<b>Для онлайн покупок</b>👤<b>Ваше ФИО: </b><code>{name}</code> <code>{cargo_id}</code> (нажмите на текст, чтобы скопировать его)

<b>Для онлайн покупок 🏪адрес: </b> <code>1-chome-1-6, Minamiikebukuro, Toshima-ku, Tokyo 171-0022, Miyagi building-501</code> (нажмите на адрес, чтобы скопировать его)

<b>Для онлайн покупок 📞номер телефона: </b><code>+817064481818</code> (нажмите на номер телефона, чтобы скопировать его)
''',
    'uniqlo_link': '🔗 <a href="https://www.uniqlo.com/jp/ja/">Интернет-магазин Uniqlo</a> (нажмите, чтобы перейти на сайт)',
    'amazon_link': '🔗 <a href="https://www.amazon.co.jp/">Онлайн-магазин Amazon Япония</a> (нажмите, чтобы перейти на сайт)',
    'rakuten_link': '🔗 <a href="https://www.rakuten.co.jp/">Онлайн-магазин Rakuten</a> (нажмите, чтобы перейти на сайт)',
    'money_information': '🇺🇿В соответствии с постановлением Кабинета Министров Республики Узбекистан №244 от 19 апреля 2025 года, с 1 мая 2025 года нормы беспошлинного ввоза международных курьерских отправлений для физических лиц устанавливаются в следующем размере:💰 200 долларов США (в месяц) ❗️',
    'form_name': '👤 Введите ФИО получателя (Фамилия, Имя, Отчество)\n💯📄 Пример: Абдуллаев Абдулла Джахонгирович\n\nУважаемый клиент, ваши данные должны соответствовать информации в биометрическом паспорте или ID-карте❗️',
    'form_phone': '📞 Введите номер телефона получателя\n📄 Пример: +998991112233\n\n💯 Убедитесь, что вы ввели правильный и действующий номер телефона❗️',
    'form_passport': '📰 Введите номер биометрического (зеленого) паспорта или ID-карты получателя❗️\n📄 Пример: AB1234567\n🖼 На изображении показано, где находится серия паспорта\n\n💯 Убедитесь, что вы ввели правильную серию паспорта❗️\nНе вводите данные заграничного паспорта❗️',
    'form_passport_incorrect': 'Упс-с-с❗️\n\n⚠️ Вы ввели неправильную серию паспорта\n🖼 На изображении показан пример серии паспорта',
    'form_passport_jsh': '🔢 Введите номер JSHSHIR (ПИНФЛ) из биометрического (зеленого) паспорта или ID-карты получателя❗️\n📄 Пример: 01234567891234\n🖼 На изображении показано, где находится ПИНФЛ паспорта\n\n💯 Убедитесь, что вы ввели правильный номер ПИНФЛ❗️\nНе вводите данные заграничного паспорта❗️',
    'form_passport_jsh_incorrect': '❗️ В введённом вами PINFL обнаружена ошибка\n\n🔍 Пожалуйста, проверьте и отправьте заново\n🖼 На изображении показан пример, как найти PINFL',
    'form_total_money': ''' <b>👤 Получатель:</b>\n<b>📰 ФИО:</b> {name}\n<b>📞 Телефон:</b> {phone}\n\n<b>💵 Полученная сумма:</b><code> 0.00\$</code>\n<b>💰 Оставшаяся допустимая сумма:</b> <code>200.00\$</code>\n<b>📊 Лимит:</b><code> 200.00\$</code> / каждый месяц ''',
    'form_address': '📍 Введите адрес получателя\n📄 Пример: г. Ташкент, Шайхонтохурский район, ул. Истиқлол, дом 12, кв. 3\n\n💯 Убедитесь, что вы ввели полный и правильный адрес❗️',
    'form_limit': '👤 Лимит получателя\n\n💵 Полученная сумма: 0.00\$\n💰 Оставшаяся допустимая сумма: 200.00\$\n📊 Лимит: 200.00\$ / каждый месяц',


    'product_name': '✅ Все данные получателя были введены полностью, теперь вы можете начать заполнять информацию о грузе.\n\n🛍 Введите название товара.\nПример: iPhone 16 Pro Max',
    'product_quantity': '🔢 Введите количество товара. Укажите количество в виде чисел. ❗️Пример: 1, 2, 3,…',
    'product_quantity_incorrect': '⚠️ Вы неправильно указали количество товара\n🔄 Пожалуйста, введите количество заново\n📄 Пример: 1, 2, ...',
    'product_per_price': '💵 Введите цену за единицу товара. Укажите стоимость в долларах США. ❗️Пример: 12\$, 20\$, 23.5\$, …',
    'product_per_price_incorrect': '⚠️ Вы неправильно указали цену за единицу товара, пожалуйста, введите цену еще раз\n❗️ Например: 12\$, 20\$, 23.5\$, ...',
    'product_total_price': '💰 Введите общую стоимость товара. Укажите общую стоимость товаров в долларах США ❗️Пример: 120\$, 200\$, 233.5\$, …',
    'product_total_price_incorrect': '⚠️ Вы неправильно указали общую стоимость товара, пожалуйста, введите цену еще раз\n❗️ Например: 120\$, 200\$, 233.5\$, ...',
    'product_saved' : '📦 Уважаемый клиент, товар сохранён!\n\nЕсли вы хотите добавить ещё товар, нажмите кнопку 🆕 <b>ДОБАВИТЬ НОВЫЙ ТОВАР</b> и заполните информацию о нём.\n\nЕсли вы уже добавили все товары, нажмите ✅ <b>ГОТОВО</b>, чтобы просмотреть свою анкету.',

    
    'tokio_location': '<b>🇯🇵 Наш офис в Токио</b>',
    'tashkent_location': '<b>🇺🇿 Наш офис в Ташкенте</b>',
    'data': '📄 МОИ ДАННЫЕ',
    'form': '✍️ ЗАПОЛНИТЬ ФОРМУ',
    'main': '🏠 ГЛАВНАЯ',
    'language': '🌐 СМЕНИТЬ ЯЗЫК',
    'choose_language': '🌐 СМЕНИТЬ ЯЗЫК',
    'russian': '🇷🇺 РУССКИЙ ЯЗЫК',
    'uzbek': '🇺🇿 O\'ZBEK TILI',
    'language_changed_ru': '🇷🇺 РУССКИЙ ЯЗЫК',
    'language_changed_uz': '🇺🇿 O\'ZBEK TILI',
  },
  'uz': {
    'take_id': '🆔 ID KO\'D OLISH',
    'name_ex': '✍️ Ism Familyangizni kiriting\n📄 Namuna: Abdullayev Abdulla',
    'phone_ex': '📞 Telefon raqamingizni kiriting\n📄 Namuna: +998777777777',
    'accept_info': '✅ TASDIQLASH',
    'cancel_info': '🚫 Ma\'lumotlaringingiz bekor qilindi',
    'confirmation_info': '📰 Ma\'lumotlaringizni tasdiqlaysizmi❓ \n\n 👤 F.I.O: {name}\n📞 Telefon nomer: {phone}',
    'accept': '✅ TASDIQLASH',
    'cancel': '❌ BEKOR QILISH',
    'full_info': '✅ Ma\'lumotlaringiz saqlandi\n\n👤 FIO: {name}\n📞 Telefon nomer: {phone}\n🆔 Kargo ID: {cargo_id}',
    'success': 'Tabriklaymiz 🎉\n\nSiz ro\'yhatdan muvaffaqiyatli o\'tdingiz ✅\nSizga Tez Cargo tomonidan 🆔 Kargo ID berildi. Endi 🛍\nMahsulot harid qilishga o\'tishingiz mumkin',
    'my_info': '''
<b>Online xarid uchun:</b>👤<b>FIOingiz: </b><code>{name}</code> <code>{cargo_id}</code> (ushbu ma'lumotingizni ustiga bosish orqali tekstni kopiya qilishingiz mumkin)

<b>Online xaridlar uchun 🏪manzil: </b> <code>1-chome-1-6, Minamiikebukuro, Toshima-ku, Tokyo 171-0022, Miyagi building-501</code> (ushbu addressni ustiga bosish orqali tekstni kopiya qilishingiz mumkin)

<b>Online xaridlar uchun 📞telefon raqam: </b><code>+817064481818</code> (ushbu telefon raqami ustiga bosish orqali tekstni kopiya qilishingiz mumkin)
''',
    'uniqlo_link': '🔗 <a href="https://www.uniqlo.com/jp/ja/">Uniqlo internet magazini</a> (websitega o\'tish uchun ko\'k tekst ustiga bosing)',
    'amazon_link': '🔗 <a href="https://www.amazon.co.jp/">Amazon Japan online marketi</a> (websitega o\'tish uchun ko\'k tekst ustiga bosing)',
    'rakuten_link': '🔗 <a href="https://www.rakuten.co.jp/">Rakuten online marketi</a> (websitega o\'tish uchun ko\'k tekst ustiga bosing)',
    'money_information': '🇺🇿O\'zbekiston Respublikasi vazirlar mahkamasining 2025-yil, 19-apreldagi, 244-sonli qaror bo\'yicha, 2025-yil, 1-maydan e\'tiboran jismoniy shaxslar tomonidan xalqaro kuryerlik jo\'natmalari orqali bojsiz olib kirish normalari quydagicha belgilangan: 💰 200\$ AQSH dollar (har oy uchun) ❗️',
    'form_name': '👤 Qabul qiluvchining FIOni kiriting (Familiya, Ism, Otasining ismi)\n💯📄 Namuna: Abdullayev Abdulla Jaxongir o\'g\'li\n\nHurmatli mijoz, ma\'lumotlaringiz biometrik passport yoki ID kartadagi ma\'lumotlar bilan bir xil bo\'lishi kerak❗️',
    'form_phone': '📞 Qabul qiluvchining telefon raqamini kiriting\n📄 Namuna: +998991112233\n\n💯 Telefon raqamni to\'g\'ri kiritganingizga va ishlaydigan raqam kiritganingizga ishonch hosil qiling❗️',
    'form_passport': '📰 Qabul qiluvchining biometrik(yashil) passport yoki ID karta raqamini kiriting❗️\n📄 Namuna: AB1234567\n🖼 Rasmda passport seriyani olish ko\'rsatilgan\n\n💯 Passport seriya raqamini to\'g\'ri kiritganingizga ishonch hosil qiling❗️\nHorijga chiqish(Zagran) passporti ma\'lumotlarini kiritmang❗️',
    'form_passport_incorrect': 'Ups-s-s❗️\n\n⚠️ Xato passport seriya kiritib qo\'ydingiz\n🖼 Rasmda Passport seriya\'ga namuna ko\'rsatilgan',
    'form_passport_correct': '✅ To\'g\'ri! Passport seriyasi qabul qilindi.',
    'form_passport_jsh': '🔢 Qabul qiluvchining biometrik(yashil) passport yoki ID kartadan JSHSHIR (PINFL) raqamini kiriting❗️\n📄 Namuna: 01234567891234\n🖼 Rasmda passportdan PINFL qayerda joylashgani ko\'rsatilgan\n\n💯 PINFL raqamini to\'g\'ri kiritganingizga ishonch hosil qiling❗️\nHorijga chiqish(Zagran) passporti ma\'lumotlarini kiritmang❗️',
    'form_passport_jsh_incorrect': '❗️ Kiritgan PINFL raqamingizda xatolik bor\n\n🔍 Iltimos, tekshirib qayta yuboring\n🖼 Rasmda PINFL qayerda joylashgani ko\'rsatilgan',
    'form_total_money': '''<b>👤 Qabul qiluvchi:</b>\n<b>📰 FIO:</b> {name}\n<b>📞 Telefon:</b> {phone}\n\n<b>💵 Qabul qilingan summa:</b><code> 0.00\$</code>\n<b>💰 Yana ruxsat etilgan summa:</b> <code>200.00\$</code>\n<b>📊 Limit:</b><code> 200.00\$</code> / har oy''',
    'form_address': '📍 Qabul qiluvchining manzilini kiriting\n📄 Namuna: Toshkent shahri, Shayxontohur tumani, Istiqlol ko\'chasi, 12-uy, 3-xonadon\n💯 Manzilni to\'liq va to\'g\'ri kiritganingizga ishonch hosil qiling❗️',
    'form_limit': '👤 Qabul qiluvchi limiti\n\n💵 Qabul qilingan summa: 0.00\$\n💰 Yana ruxsat etilgan summa: 200.00\$\n📊 Limit: 200.00\$ / har oy',


    'product_name': '✅ Qabul qiluvchining barcha ma\'lumotlari to\'liq kiritildi, endi yuk haqida ma\'lumot to\'ldirishni boshlashingiz mumkin.\n\n🛍 Mahsulot nomini kiriting.\nNamuna: iPhone 16 Pro Max',
    'product_quantity': '🔢 Mahsulotni miqdorini kiriting. Mahsulot miqdorini son ko\'rinishida kiriting. ❗️ Masalan: 1, 2, 3,..."',
    'product_quantity_incorrect': '⚠️ Mahsulot sonini hato kiritdingiz\n🔄 Mahsulot sonini qayta kiriting\n📄 Namuna: 1, 2, ...',
    'product_per_price': '💵 Mahsulotni donabay narxini kiriting. Mahsulot narxini AQSH dollaridagi qiymatini kiriting. ❗️ Masalan: 12\$, 20\$, 23.5, ...',
    'product_per_price_incorrect': '⚠️ Mahsulotni donabay narxini noto\'g\'ri kiritdingiz\n🔄 Mahsulot donabay narxini qaytadan kiriting \n❗️ Masalan: 12\$, 20\$, 23.5\$, ...',
    'product_total_price': '💰 Mahsulotni umumiy narxini kiriting. Mahsulotlar narxini AQSH dollaridagi umumiy qiymatini kiriting. Mahsulot narxini son ko\'rinishida yozing! ❗️Masalan: 120\$, 200\$, 233.5, ...',
    'product_total_price_incorrect': '⚠️ Mahsulotni umumiy narxini noto\'g\'ri kiritdingiz\n🔄 Umumiy narxni qaytadan kiriting\n❗️ Masalan: 123\$, 200\$, 233.5\$, ...',
    'product_saved' : '''📦 Hurmatli mijoz mahsulot saqlandi!\n\nAgar yana mahsulot qo'shmoqchi bo'lsangiz  🆕 <b>YANGI MAHSULOT QO'SHISH</b> tugmasini bosib mahsulot qo'shishingiz mumkin!\n\nMahsulotlaringiz ma'lumotlarini qo'shib bo'lgan bo'lsangiz, ✅ <b>TAYYOR</b> ni bosish orqali anketangizni ko'rsangiz bo'ladi''',


    'tokio_location': '<b>🇯🇵 Tokiodagi ofisimiz</b>',
    'tashkent_location': '<b>🇺🇿 Toshkentdagi ofisimiz</b>',
    'data': '📄 MENING MA\'LUMOTLARIM',
    'form': '✍️ FORMANI TO‘LDIRISH',
    'main': '🏠 BOSH SAHIFA',
    'language': '🌐 TILNI O‘ZGARTIRISH',
    'choose_language': '🌐 TILNI O‘ZGARTIRISH',
    'russian': '🇷🇺 RUS TILI',
    'uzbek': '🇺🇿 OʻZBEK TILI',
    'language_changed_ru': '🇷🇺 РУССКИЙ ЯЗЫК',
    'language_changed_uz': '🇺🇿 O\'ZBEK TILI',
  },
};

String t(int chatId, String key) {
  final lang = getUserLanguage(chatId);
  return messages[lang]?[key] ?? key;
}

ReplyKeyboardMarkup buildMainKeyboardUserFound(int chatId) {
  return ReplyKeyboardMarkup(
    keyboard: [
      [
        KeyboardButton(text: t(chatId, 'data')),
        KeyboardButton(text: t(chatId, 'form')),
      ],
      [
        KeyboardButton(text: t(chatId, 'main')),
        KeyboardButton(text: t(chatId, 'language')),
      ],
    ],
    resizeKeyboard: true,
    oneTimeKeyboard: false,
  );
}

ReplyKeyboardMarkup buildMainKeyboardUserNotFound(int chatId) {
  return ReplyKeyboardMarkup(
    keyboard: [
      [
        KeyboardButton(text: t(chatId, 'take_id')),
      ],
      [
        KeyboardButton(text: t(chatId, 'main')),
        KeyboardButton(text: t(chatId, 'language')),
      ],
    ],
    resizeKeyboard: true,
    oneTimeKeyboard: false,
  );
}

ReplyKeyboardMarkup buildMainKeyboardConfirmationUserInfo(int chatId) {
  return ReplyKeyboardMarkup(
    keyboard: [
      [
        KeyboardButton(text: t(chatId, 'accept')),
        KeyboardButton(text: t(chatId, 'cancel')),

      ],
      [
        KeyboardButton(text: t(chatId, 'main')),
      ],
    ],
    resizeKeyboard: true,
    oneTimeKeyboard: false,
  );
}

ReplyKeyboardMarkup buildLanguageKeyboard(int chatId) {
  return ReplyKeyboardMarkup(
    keyboard: [
      [
        KeyboardButton(text: messages['ru']!['uzbek']!),
        KeyboardButton(text: messages['ru']!['russian']!),
      ],
      [
        KeyboardButton(text: t(chatId, 'main')),
      ],
    ],
    resizeKeyboard: true,
    oneTimeKeyboard: false,
  );
}

ReplyKeyboardMarkup buildLanguageKeyboardOnlyMain(int chatId) {
  return ReplyKeyboardMarkup(
    keyboard: [
      [
        KeyboardButton(text: t(chatId, 'main')),
      ],
    ],
    resizeKeyboard: true,
    oneTimeKeyboard: false,
  );
}


void main() async {
  const botToken = '8173720443:AAGmUSLjGyGAl-yqCWHTF-NZvfWNtc0f764';

  final bot = TeleDart(
    botToken,
    Event((await Telegram(botToken).getMe()).username!),
  );

  bot.start();
  print('Bot started...');

  bot.onCommand('start').listen((message) {
    print('🚀 User sent /start: ${message.chat.id}');
    final chatId = message.chat.id;

    bot.sendMessage(
      chatId,
      t(chatId, '/start'),
      replyMarkup: userExists ? buildMainKeyboardUserFound(chatId) : buildMainKeyboardUserNotFound(chatId),
    );
  });


  // Handle all button presses in one place so texts can be localized
  bot.onMessage().listen((message) async {
    final chatId = message.chat.id;
    final text = message.text ?? '';

    // Main menu button - clear form states
    if (text == t(chatId, 'main')) {
      print('🏠 Main menu pressed: $chatId');
      
      // Clear form states when returning to main menu
      if (userStates[chatId]?.startsWith('awaiting_form') == true) {
        userStates.remove(chatId);
        formPhotoMessageIds.remove(chatId);
      }
      
      bot.sendMessage(
        chatId,
        t(chatId, 'main'),
        replyMarkup: userExists
            ? buildMainKeyboardUserFound(chatId)
            : buildMainKeyboardUserNotFound(chatId),
      );
      return;
    }

    if (text == t(chatId, 'take_id')) {
      print('🌐 User wants take_id: $chatId');
      // Start data collection: ask for name
      userStates[chatId] = 'awaiting_name';
      bot.sendMessage(
        chatId,
        t(chatId, 'name_ex'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      return;
    }

    // If we are waiting for the user's name
    if (userStates[chatId] == 'awaiting_name') {
      print('✍️ Received name from $chatId: $text');
      userNames[chatId] = text;
      // Next, ask for phone
      userStates[chatId] = 'awaiting_phone';
      bot.sendMessage(
        chatId,
        t(chatId, 'phone_ex'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      return;
    }

    // If we are waiting for the user's phone
    if (userStates[chatId] == 'awaiting_phone') {
      print('📞 Received phone from $chatId: $text');
      userPhones[chatId] = text;

      // Move to confirmation step
      final name = userNames[chatId] ?? '';
      final phone = userPhones[chatId] ?? '';
      print('✅ Completed data for $chatId -> name: $name, phone: $phone');
      final confirmationText = t(chatId, 'confirmation_info')
          .replaceAll('{name}', name)
          .replaceAll('{phone}', phone);
      userStates[chatId] = 'awaiting_confirmation';

      bot.sendMessage(
        chatId,
        confirmationText,
        replyMarkup: buildMainKeyboardConfirmationUserInfo(chatId),
      );
      return;
    }

    // Handle confirmation: ACCEPT
    if (userStates[chatId] == 'awaiting_confirmation' &&
        text == t(chatId, 'accept')) {
      print('✅ User confirmed data: $chatId');
      userStates.remove(chatId);

      userExists = true;

      await bot.sendMessage(
        chatId,
        t(chatId, 'full_info')
            .replaceAll('{name}', userNames[chatId] ?? '')
            .replaceAll('{phone}', userPhones[chatId] ?? '')
            .replaceAll('{cargo_id}', '$chatId'),
      );
      await bot.sendMessage(
        chatId,
        t(chatId, 'success'),
        replyMarkup: buildMainKeyboardUserFound(chatId),
      );
      return;
    }

    // Handle confirmation: CANCEL
    if (userStates[chatId] == 'awaiting_confirmation' &&
        text == t(chatId, 'cancel')) {
      print('❌ User cancelled data: $chatId');

      // Clear stored data and state
      userStates.remove(chatId);
      userNames.remove(chatId);
      userPhones.remove(chatId);

      bot.sendMessage(
        chatId,
        t(chatId, 'cancel_info'),
        replyMarkup: buildMainKeyboardUserNotFound(chatId),
      );
      return;
    }


    // Language selection handlers - check BEFORE form states
    // Select Uzbek (match both Russian and Uzbek labels)
    if (text == messages['ru']!['uzbek']! ||
        text == messages['uz']!['uzbek']!) {
      userLanguages[chatId] = 'uz';
      print('🇺🇿 User selected Uzbek: $chatId');
      
      // Clear form states when changing language
      if (userStates[chatId]?.startsWith('awaiting_form') == true) {
        userStates.remove(chatId);
        formPhotoMessageIds.remove(chatId);
      }

      bot.sendMessage(
        chatId,
        t(chatId, 'language_changed_uz'),
        replyMarkup: userExists
            ? buildMainKeyboardUserFound(chatId)
            : buildMainKeyboardUserNotFound(chatId),
      );
      return;
    }

    // Select Russian
    if (text == messages['ru']!['russian']! ||
        text == '🇷🇺 РУССКИЙ ЯЗЫК') {
      userLanguages[chatId] = 'ru';
      print('🇷🇺 User selected Russian: $chatId');
      
      // Clear form states when changing language
      if (userStates[chatId]?.startsWith('awaiting_form') == true) {
        userStates.remove(chatId);
        formPhotoMessageIds.remove(chatId);
      }

      bot.sendMessage(
        chatId,
        t(chatId, 'language_changed_ru'),
        replyMarkup: userExists
            ? buildMainKeyboardUserFound(chatId)
            : buildMainKeyboardUserNotFound(chatId),
      );
      return;
    }

    // Change language button
    if (text == t(chatId, 'language')) {
      print('🌐 User wants to change language: $chatId');
      bot.sendMessage(
        chatId,
        t(chatId, 'choose_language'),
        replyMarkup: buildLanguageKeyboard(chatId),
      );
      return;
    }

    // Show user's saved info
    if (text == t(chatId, 'data')) {
      final name = userNames[chatId] ?? '';
      final infoText = t(chatId, 'my_info')
          .replaceAll('{name}', name)
          .replaceAll('{cargo_id}', '$chatId');

      await bot.sendMessage(
        chatId,
        infoText,
        parseMode: 'HTML',
      );

      await bot.sendPhoto(
        chatId,
        io.File('assets/uniqlo.jpg'),
        caption: t(chatId, 'uniqlo_link'),
        parseMode: 'HTML',
      );
       await bot.sendPhoto(
        chatId,
        io.File('assets/amazon.jpg'),
        caption: t(chatId, 'amazon_link'),
        parseMode: 'HTML',
      );
       await bot.sendPhoto(
        chatId,
        io.File('assets/rakuten.jpg'),
        caption: t(chatId, 'rakuten_link'),
        parseMode: 'HTML',
      );

      final locationMessage = await bot.sendLocation(
        chatId,
        35.723456,
        139.711528
      );

      await bot.sendMessage(
        chatId,
        t(chatId, 'tokio_location'),
        replyToMessageId: locationMessage.messageId,
        parseMode: 'HTML',
      );

      final locationMessageTashkent = await bot.sendLocation(
        chatId,
          41.293199,
          69.289447
      );

      await bot.sendMessage(
        chatId,
        t(chatId, 'tashkent_location'),
        replyToMessageId: locationMessageTashkent.messageId,
        parseMode: 'HTML',
      );

      return;
    }


    // If we are waiting for the form name, delete only the photo message
    if (userStates[chatId] == 'awaiting_form_name') {
      print('✍️ Received form name from $chatId: $text');
      
      // Delete the photo message if it exists
      if (formPhotoMessageIds[chatId] != null) {
        try {
          await bot.deleteMessage(chatId, formPhotoMessageIds[chatId]!);
        } catch (e) {
          print('Error deleting photo message: $e');
        }
        formPhotoMessageIds.remove(chatId);
      }
      
      // Save the form name
      formNames[chatId] = text;
      
      // Move to phone collection step
      userStates[chatId] = 'awaiting_form_phone';
      
      // Send form_phone message
      await bot.sendMessage(
        chatId,
        t(chatId, 'form_phone'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      
      return;
    }

    // If we are waiting for the form phone
    if (userStates[chatId] == 'awaiting_form_phone') {
      print('📞 Received form phone from $chatId: $text');
      formPhones[chatId] = text;

      userStates[chatId] = 'awaiting_form_passport';

      // Send form_passport message with photo
      await bot.sendPhoto(
        chatId,
        io.File('assets/passport_id.jpg'), // Example image, user will change
        caption: t(chatId, 'form_passport'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );

      return;
    }

    // If we are waiting for the form passport
    if (userStates[chatId] == 'awaiting_form_passport') {
      print('📰 Received form passport from $chatId: $text');
      
      // Validate passport format: 2 uppercase letters followed by 7 digits (e.g., AB1234567)
      final passportPattern = RegExp(r'^[A-Z]{2}\d{7}$');
      
      if (passportPattern.hasMatch(text)) {
        // Correct format
        formPassports[chatId] = text;
        userStates[chatId] = 'awaiting_form_passport_jsh';
        
        // Send form_total_money message
        await bot.sendMessage(
          chatId,
          t(chatId, 'form_total_money', )
              .replaceAll('{name}', formNames[chatId] ?? '')
              .replaceAll('{phone}', formPhones[chatId] ?? ''),
          replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
          parseMode: 'HTML',
        );
        
        // Automatically send passport_jsh photo
        await bot.sendPhoto(
          chatId,
          io.File('assets/passport_jsh.jpg'), // Example image, user will change
          caption: t(chatId, 'form_passport_jsh'),
          replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
        );
      } else {
        // Incorrect format - send image with incorrect message
        await bot.sendPhoto(
          chatId,
          io.File('assets/passport_id.jpg'),
          caption: t(chatId, 'form_passport_incorrect'),
          replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
        );
      }
      
      return;
    }

    // If we are waiting for the form passport JSHSHIR
    if (userStates[chatId] == 'awaiting_form_passport_jsh') {
      print('🔢 Received form JSHSHIR from $chatId: $text');
      
      // Validate JSHSHIR format: exactly 14 digits (e.g., 01234567891234)
      final jshshirPattern = RegExp(r'^\d{14}$');
      
      if (jshshirPattern.hasMatch(text)) {
        // Correct format
        formJshshir[chatId] = text;
        userStates[chatId] = 'awaiting_form_address';
        
        // Send form_address message
        await bot.sendMessage(
          chatId,
          t(chatId, 'form_address'),
          replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
        );
      } else {
        // Incorrect format - send image with incorrect message
        await bot.sendPhoto(
          chatId,
          io.File('assets/passport_jsh.jpg'), // Example image, user will change
          caption: t(chatId, 'form_passport_jsh_incorrect'),
          replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
        );
      }
      
      return;
    }

    // If we are waiting for the form address
    if (userStates[chatId] == 'awaiting_form_address') {
      print('📍 Received form address from $chatId: $text');
      formAddresses[chatId] = text;
      userStates.remove(chatId);
      
      // Send form_limit message
      await bot.sendMessage(
        chatId,
        t(chatId, 'form_limit'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      
      // Automatically send product_name image based on language
      final lang = getUserLanguage(chatId);
      final productImagePath = lang == 'uz' 
          ? 'assets/product_name_uz.jpg'  // Uzbek language image
          : 'assets/product_name.jpg'; // Russian language image
      
      userStates[chatId] = 'awaiting_product_name';
      
      await bot.sendPhoto(
        chatId,
        io.File(productImagePath),
        caption: t(chatId, 'product_name'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      
      return;
    }

    // If we are waiting for the product name
    if (userStates[chatId] == 'awaiting_product_name') {
      print('🛍 Received product name from $chatId: $text');
      productNames[chatId] = text;
      userStates[chatId] = 'awaiting_product_quantity';
      
      // Send product_quantity image based on language
      final lang = getUserLanguage(chatId);
      final productQuantityImagePath = lang == 'uz' 
          ? 'assets/product_quantity_uz.jpg'  // Uzbek language image (user will change)
          : 'assets/product_quantity.jpg'; // Russian language image (user will change)
      
      await bot.sendPhoto(
        chatId,
        io.File(productQuantityImagePath),
        caption: t(chatId, 'product_quantity'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      
      return;
    }

    // If we are waiting for the product quantity
    if (userStates[chatId] == 'awaiting_product_quantity') {
      print('🔢 Received product quantity from $chatId: $text');
      productQuantities[chatId] = text;
      userStates[chatId] = 'awaiting_product_per_price';
      
      // Send product_per_price image based on language
      final lang = getUserLanguage(chatId);
      final productPerPriceImagePath = lang == 'uz' 
          ? 'assets/product_price_uz.jpg'  // Uzbek language image (user will change)
          : 'assets/product_price.jpg'; // Russian language image (user will change)
      
      await bot.sendPhoto(
        chatId,
        io.File(productPerPriceImagePath),
        caption: t(chatId, 'product_per_price'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      
      return;
    }

    // If we are waiting for the product per price
    if (userStates[chatId] == 'awaiting_product_per_price') {
      print('💵 Received product per price from $chatId: $text');
      productPerPrices[chatId] = text;
      userStates[chatId] = 'awaiting_product_total_price';
      
      // Send product_total_price image based on language
      final lang = getUserLanguage(chatId);
      final productTotalPriceImagePath = lang == 'uz' 
          ? 'assets/product_total_price_uz.jpg'  // Uzbek language image (user will change)
          : 'assets/product_total_price.jpg'; // Russian language image (user will change)
      
      await bot.sendPhoto(
        chatId,
        io.File(productTotalPriceImagePath),
        caption: t(chatId, 'product_total_price'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      
      return;
    }

    if (text == t(chatId, 'form')) {
      // Set state to await form name
      userStates[chatId] = 'awaiting_form_name';

      final photoMessage = await bot.sendPhoto(
        chatId,
        io.File('assets/money_information.jpg'),
        caption: t(chatId, 'money_information'), replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
      );
      
      // Store the photo message ID
      formPhotoMessageIds[chatId] = photoMessage.messageId;

      await bot.sendMessage(
         chatId,
         t(chatId, 'form_name'),
        replyMarkup: buildLanguageKeyboardOnlyMain(chatId),
       );
      
      return;
    }

  });
  }