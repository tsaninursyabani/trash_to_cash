import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class CaptchaWidget extends StatefulWidget {
  final Function(String token) onVerified;

  const CaptchaWidget({
    Key? key,
    required this.onVerified,
  }) : super(key: key);

  @override
  State<CaptchaWidget> createState() => _CaptchaWidgetState();
}

class _CaptchaWidgetState extends State<CaptchaWidget> {
  bool verified = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri(
            "http://192.168.18.218:5000/api/captcha-page",
          ),
        ),
        onWebViewCreated: (controller) {
          controller.addJavaScriptHandler(
            handlerName: 'captchaSuccess',
            callback: (args) {
              final token = args.first;

              widget.onVerified(token);

              setState(() {
                verified = true;
              });

              return;
            },
          );
        },
      ),
    );
  }
}