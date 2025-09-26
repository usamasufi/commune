import 'package:commune/views/auth/varification_view.dart';
import 'package:commune/views/auth/login_view.dart';
import 'package:commune/views/auth/register_view.dart';
import 'package:commune/views/home/home_view.dart';
import 'package:commune/views/home/start_chat/chat_view.dart';
import 'package:commune/views/home/start_chat/start_chat_view.dart';
import 'package:commune/views/splash/splash_view.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  // Route names (don’t mistype strings)
  static const String splash = '/splash';
  static const String register = '/register';
  static const String varification = '/varification';
  static const String login = '/login';
  static const String home = '/home';
  static const String startChat = '/startChat';
  static const String chat = '/chat';

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashView());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterView());
      case varification:
        // final args = settings.arguments as String?;

        // if (args == null) {
        //   return MaterialPageRoute(
        //     builder: (_) =>
        //         const Scaffold(body: Center(child: Text("Invalid arguments"))),
        //   );
        // }
        return MaterialPageRoute(
          builder: (_) => const VarificationView(
            // varificationId: "varificationId"
          ),
        );
      case login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeView());
      case startChat:
        return MaterialPageRoute(builder: (_) => const StartChatView());
      case chat:
        final args = settings.arguments as Map<String, dynamic>?;

        if (args == null || args["name"] == null || args["number"] == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text("Invalid chat arguments")),
            ),
          );
        }

        return MaterialPageRoute(
          builder: (_) => ChatView(
            name: args["name"] as String,
            number: args["number"] as String,
            signedIn: args["signedIn"] as bool? ?? false, // ✅ safe default
          ),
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
