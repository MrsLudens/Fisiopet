import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

const purple = Color(0xFFB89ADE);
const blue = Color(0xFF96CEE5);

const petGradient = LinearGradient(
  colors: [
    Color(0xFFE1CEF8),
    Color(0xFFE8F2FF),
  ],
);

class DesignAsset extends StatelessWidget {
  final String name;
  final double? width;
  final double? height;

  const DesignAsset(
    this.name, {
    super.key,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(
        'assets/figma/$name.svg',
        width: width,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}

class DesignWaves extends StatelessWidget {
  final bool intro;
  final bool selected;
  final bool register;
  final bool compact;
  final bool purpleHeader;

  const DesignWaves({
    super.key,
    this.intro = false,
    this.selected = false,
    this.register = false,
    this.compact = false,
    this.purpleHeader = false,
  });

  Widget _vector(
    String name,
    double left,
    double top,
    double width,
    double height,
    double angle,
    double scale,
  ) {
    final assetWidth = intro
        ? (name.endsWith('Top') ? 456.901 : 434.526)
        : compact
            ? 507.209
            : 709.774;

    final assetHeight = intro
        ? (name.endsWith('Top') ? 678.217 : 704.681)
        : compact
            ? 738.926
            : 913.627;

    return Positioned(
      left: left * scale,
      top: top * scale,
      width: width * scale,
      height: height * scale,
      child: Center(
        child: Transform.rotate(
          angle: angle * math.pi / 180,
          child: DesignAsset(
            name,
            width: assetWidth * scale,
            height: assetHeight * scale,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / 440;

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (intro) ...[
                _vector(
                  selected ? 'selectTop' : 'startTop',
                  -326.45,
                  -222.9,
                  813.808,
                  724.026,
                  61.67,
                  scale,
                ),
                _vector(
                  selected ? 'selectBottom' : 'startBottom',
                  -12.42,
                  constraints.maxHeight / scale - 547.66,
                  827.881,
                  740.38,
                  -121.76,
                  scale,
                ),
              ] else if (compact)
                _vector(
                  purpleHeader ? 'purpleTop' : 'homeTop',
                  -240,
                  -381.6,
                  891,
                  866.28,
                  130.67,
                  scale,
                )
              else ...[
                _vector(
                  register ? 'registerTop' : 'formTop',
                  register ? -332 : -323,
                  register ? -340 : -348,
                  1136.635,
                  1048,
                  117.09,
                  scale,
                ),
                Positioned(
                  left: -213 * scale,
                  top: constraints.maxHeight - 425 * scale,
                  width: 817.21 * scale,
                  height: 768.654 * scale,
                  child: Center(
                    child: Transform.rotate(
                      angle: -53.92 * math.pi / 180,
                      child: DesignAsset(
                        register ? 'registerBottom' : 'formBottom',
                        width: 456.901 * scale,
                        height: 678.217 * scale,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class PageBackground extends StatelessWidget {
  final Widget child;
  final bool login;
  final bool register;
  final bool selected;

  const PageBackground({
    super.key,
    required this.child,
    this.login = false,
    this.register = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: DesignWaves(
                  intro: !login,
                  register: register,
                  selected: selected,
                ),
              ),
              SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Brand extends StatelessWidget {
  final double size;
  final bool wordmark;

  const Brand({
    super.key,
    this.size = 225,
    this.wordmark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/figma/${wordmark ? 'logo' : 'mark'}.png',
      width: size,
      height: wordmark ? size : size * 192 / 225,
      fit: BoxFit.cover,
      semanticLabel: 'FisioPet',
    );
  }
}

class ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const ActionButton({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}