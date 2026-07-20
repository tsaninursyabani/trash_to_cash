import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class CaptchaScreen extends StatefulWidget {
  const CaptchaScreen({super.key});

  @override
  State<CaptchaScreen> createState() => _CaptchaScreenState();
}

class _CaptchaScreenState extends State<CaptchaScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Verifikasi CAPTCHA"),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri(
            "http://192.168.18.218:5000/api/captcha-page",
          ),
        ),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
        ),
        onWebViewCreated: (controller) {
          controller.addJavaScriptHandler(
            handlerName: "captchaSuccess",
            callback: (args) {
              Navigator.pop(
                context,
                args.first.toString(),
              );
              return null;
            },
          );
        },
      ),
    );
  }
}