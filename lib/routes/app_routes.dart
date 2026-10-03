import 'package:commune/views/auth/varification_view.dart';
import 'package:commune/views/auth/login_view.dart';
import 'package:commune/views/auth/register_view.dart';
import 'package:commune/views/home/contact_details_view.dart';
import 'package:commune/views/home/home_view.dart';
import 'package:commune/views/home/start_chat/chat_view.dart';
import 'package:commune/views/home/start_chat/start_chat_view.dart';
import 'package:commune/views/splash/splash_view.dart';
import 'package:flutter/material.dart';
import 'package:commune/views/home/forward_view.dart';

class AppRoutes {
  // Route names (don’t mistype strings)
  static const String splash = '/splash';
  static const String register = '/register';
  static const String varification = '/varification';
  static const String login = '/login';
  static const String home = '/home';
  static const String startChat = '/startChat';
  static const String chat = '/chat';
  static const String forward = '/forward';
  static const String contactDetails = '/contactDetails';

  static Route<dynamic> _invalidArguments(String screen) => MaterialPageRoute(
    builder: (_) =>
        Scaffold(body: Center(child: Text('Invalid $screen arguments'))),
  );

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashView());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterView());
      case varification:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => VarificationView(email: email),
        );
      case login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeView());
      case startChat:
        return MaterialPageRoute(builder: (_) => const StartChatView());
      case chat:
        final args = settings.arguments as Map<String, dynamic>?;
        final name = args?['name'] as String?;
        final number = args?['number'] as String?;
        if (name == null || number == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Invalid chat arguments')),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => ChatView(name: name, number: number),
        );
      case forward:
        final texts = settings.arguments as List<String>? ?? const [];
        return MaterialPageRoute(builder: (_) => ForwardView(texts: texts));
      case contactDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        final name = args?['name'] as String?;
        final number = args?['number'] as String?;
        if (name == null || number == null) {
          return _invalidArguments('contact details');
        }
        return MaterialPageRoute(
          builder: (_) => ContactDetailsView(name: name, number: number),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text("No route defined for ${settings.name}")),
          ),
        );
    }
  }
}
