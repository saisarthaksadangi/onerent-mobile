
import 'package:connection_notifier/connection_notifier.dart';
import 'package:flutter/material.dart';



class CustomConnectionNotifier extends StatelessWidget {
  final Widget child;
  final double height;
  final Alignment alignment;

  const CustomConnectionNotifier({
    super.key,
    required this.child,
    this.height = 50.0,
    this.alignment = Alignment.bottomLeft,
  });

  @override
  Widget build(BuildContext context) {
    return LocalConnectionNotifier(
      connectionNotificationOptions: ConnectionNotificationOptions(
        connectedText: "Welcome back!!",
        disconnectedText: "Connection Lost",
        animationDuration: const Duration(seconds: 2),
        pauseConnectionListenerWhenAppInBackground: true,
        height: height,
        alignment: alignment,
      ),
      child: child,
    );
  }
}





class ConnectionCheck extends StatelessWidget {
  final Widget connectedWidget;
  final Widget disconnectedWidget;

  const ConnectionCheck({
    super.key,
    required this.connectedWidget,
    required this.disconnectedWidget,
  });

  @override
  Widget build(BuildContext context) {
    return ConnectionNotifierToggler(
      onConnectionStatusChanged: (connected) {
        if (connected == null) return; // Initialization phase
        if (connected) {
          // Connected
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Connected'),
              duration: Duration(seconds: 3),
            ),
          );
        }
      },
      connected: connectedWidget,
      disconnected: disconnectedWidget,
    );
  }
}
