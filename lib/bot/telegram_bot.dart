// import 'package:teledart/teledart.dart';
//
// class MyTelegramBot {
//   final String token;
//   late final TeleDart bot;
//
//   MyTelegramBot(this.token) {
//     bot = TeleDart(token, Event(token));
//     _registerHandlers();
//   }
//
//   void _registerHandlers() {
//     bot.onCommand('start').listen((message) {
//       bot.sendMessage(
//         message.chat.id,
//         'Что умеет этот бот?\n\n'
//             'Поможет вам получить адрес в Японии для онлайн покупок '
//             'и отправить ваши посылки из Японии в Узбекистан.',
//         replyMarkup: ReplyKeyboardMarkup(
//           keyboard: [
//             [KeyboardButton(text: 'СТАРТ')]
//           ],
//           resizeKeyboard: true,
//           oneTimeKeyboard: false,
//         ),
//       );
//     });
//
//     bot.onMessage(keyword: 'СТАРТ').listen((message) {
//       bot.sendMessage(
//         message.chat.id,
//         'Выберите действие 👇',
//       );
//     });
//   }
//
//   void startPolling() {
//     bot.start();
//     print('Bot started with polling');
//   }
// }
