import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/container_dimension_controller.dart';

/// Page 1 ('/'): Controls the shared circle radius via Provider and navigates
/// to Page 2 using Navigator.pushNamed('/second').
class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  final TextEditingController _radiusInputController = TextEditingController();

  @override
  void dispose() {
    _radiusInputController.dispose();
    super.dispose();
  }

  void _handleUpdate() {
    final controller = context.read<ContainerDimensionController>();
    final updated = controller.validateAndUpdate(_radiusInputController.text);
    if (updated) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Đã cập nhật bán kính thành ${controller.radius.toInt()} px',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Page 1 • Provider Studio'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CirclePreviewCard(),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Điều chỉnh bán kính',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Chỉ nhập số nguyên (0–9) trong khoảng 10 đến 200.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 16),
                          Consumer<ContainerDimensionController>(
                            builder: (context, controller, _) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextField(
                                    controller: _radiusInputController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    onChanged: (_) => controller.clearError(),
                                    onSubmitted: (_) => _handleUpdate(),
                                    decoration: InputDecoration(
                                      labelText: 'Bán kính (10 - 200)',
                                      hintText: 'VD: 80',
                                      prefixIcon: const Icon(Icons.adjust),
                                      suffixText: 'px',
                                      border: const OutlineInputBorder(),
                                      errorText: controller.errorMessage,
                                      errorStyle: const TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _handleUpdate,
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Cập nhật'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/second'),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Đi tới Page 2 (pushNamed)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CirclePreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.primaryContainer.withOpacity(0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.primary.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Consumer<ContainerDimensionController>(
          builder: (context, controller, _) {
            final diameter = controller.radius * 2;
            return Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    const maxBoxHeight =
                        ContainerDimensionController.maxRadius * 1.4;
                    final scaleBox = constraints.maxWidth <
                            ContainerDimensionController.maxRadius * 2
                        ? constraints.maxWidth
                        : ContainerDimensionController.maxRadius * 2.0;
                    return SizedBox(
                      width: double.infinity,
                      height: maxBoxHeight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: scaleBox < 400 ? 400 : scaleBox,
                          height: 400,
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              width: diameter,
                              height: diameter,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    colorScheme.primary,
                                    colorScheme.tertiary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        colorScheme.primary.withOpacity(0.32),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: diameter >= 64
                                  ? Text(
                                      '${controller.radius.toInt()}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Bán kính hiện tại: ${controller.radius.toInt()} px '
                  '(Đường kính: ${diameter.toInt()} px)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
