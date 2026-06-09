import 'package:teledart/teledart.dart';
import 'package:teledart/telegram.dart';
import 'package:teledart/model.dart';

void main() async {
  const botToken = '8173720443:AAGmUSLjGyGAl-yqCWHTF-NZvfWNtc0f764';

  final bot = TeleDart(
    botToken,
    Event((await Telegram(botToken).getMe()).username!),
  );

  bot.start();
  print('Bot started...');

  // Listen for the custom START button press
  bot.onMessage(keyword: 'СТАРТ').listen((message) {
    print('🚀 User pressed СТАРТ: ${message.chat.id}');

    bot.sendMessage(
      message.chat.id,
      'Выберите действие 👇',
      replyMarkup: ReplyKeyboardMarkup(
        keyboard: [
          [KeyboardButton(text: 'Опция 1'), KeyboardButton(text: 'Опция 2')],
          [KeyboardButton(text: 'ПОМОЩЬ'), KeyboardButton(text: 'НАСТРОЙКИ')],
        ],
        resizeKeyboard: true,
        oneTimeKeyboard: false,
      ),
    );
  });
}
