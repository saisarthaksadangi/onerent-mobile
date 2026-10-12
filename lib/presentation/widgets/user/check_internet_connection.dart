import 'package:connection_notifier/connection_notifier.dart';
import 'package:flutter/material.dart';



class CustomConnectionNotifier extends StatelessWidget {
  final Widget child;
  final double height;
  final Alignment alignment;

  const CustomConnectionNotifier({
    Key? key,
    required this.child,
    this.height = 50.0,
    this.alignment = Alignment.bottomLeft,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LocalConnectionNotifier(
      connectionNotificationOptions: ConnectionNotificationOptions(
        connectedText: "Welcome back!!",
        disconnectedText: "Connection Lost",
        animationDuration: Duration(seconds: 2),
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
    Key? key,
    required this.connectedWidget,
    required this.disconnectedWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ConnectionNotifierToggler(
      onConnectionStatusChanged: (connected) {
        if (connected == null) return; // Initialization phase
        if (connected) {
          // Connected
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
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
