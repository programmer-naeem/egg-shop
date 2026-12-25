import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'content_width.dart';
import 'text/typography.dart';

/// A form on a page of its own. The button stays above the keyboard, so
/// saving never needs a scroll.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    required this.formKey,
    required this.title,
    required this.children,
    required this.action,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final List<Widget> children;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.all(context.dimensions.space.s16);

    return Scaffold(
      appBar: AppBar(title: HeadingLevel2Text(title)),
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            children: [
              Expanded(
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    padding: padding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ),
              Padding(padding: padding, child: action),
            ],
          ),
        ),
      ),
    );
  }
}
