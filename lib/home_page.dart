import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final steps = ValueNotifier<int>(0);
  final status = ValueNotifier<String>("");

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  void onStepCount(StepCount event) {
    debugPrint("$event");
    steps.value = event.steps;
  }

  void onPedestrianStatusChange(PedestrianStatus event) {
    debugPrint('status changed: $event');
    status.value = event.toString();
  }

  Future<bool> _checkActivityRecognitionPermission() async {
    bool granted = await Permission.activityRecognition.isGranted;

    if (!granted) {
      granted =
          await Permission.activityRecognition.request() ==
          PermissionStatus.granted;
    }

    return granted;
  }

  Future<void> initPlatformState() async {
    bool granted = await _checkActivityRecognitionPermission();
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "The app will not work without permition. Go to settings and active",
          ),
        ),
      );
      return;
    }

    Pedometer.pedestrianStatusStream.listen(onPedestrianStatusChange).onError((
      error,
    ) {
      debugPrint(error.toString());
    });

    Pedometer.stepCountStream.listen(onStepCount).onError((error) {
      steps.value = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pedometer")),
      body: SafeArea(
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              ValueListenableBuilder(
                valueListenable: steps,
                builder: (context, value, child) {
                  return Text("Steps: ${steps.value}");
                },
              ),
              ValueListenableBuilder(
                valueListenable: status,
                builder: (context, value, child) {
                  return Text(status.value);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
