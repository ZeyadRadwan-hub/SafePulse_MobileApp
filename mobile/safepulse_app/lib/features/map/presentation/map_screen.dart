import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/care_dtos.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/safepulse_colors.dart';
import '../../../core/widgets/glass_widgets.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  String filter = 'nearest';
  String query = '';
  List<FacilityDto> facilities = [];
  bool loading = true;
  double mapZoom = 1.0;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      facilities = await ref
          .read(careRepositoryProvider)
          .facilities(query: query, filter: filter);
    } catch (_) {
      facilities = [];
    }
    if (mounted) setState(() => loading = false);
  }

  void _directions(FacilityDto facility) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SafePulseColors.surfaceCard,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              facility.nameAr,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'المسافة ${facility.distanceKm.toStringAsFixed(1)} كم • انتظار ${facility.waitTimeMinutes} دقيقة',
              style: const TextStyle(color: SafePulseColors.textSecondary),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: facility.phone.isEmpty
                  ? null
                  : () => launchUrl(Uri.parse('tel:${facility.phone}')),
              icon: const Icon(Icons.phone_rounded),
              label: Text(
                facility.phone.isEmpty ? 'لا يوجد هاتف' : facility.phone,
              ),
            ),
            const SizedBox(height: 8),
            MintGradientButton(
              label: 'فتح الاتجاهات',
              icon: Icons.directions_rounded,
              onPressed: () async {
                await launchUrl(
                  Uri.parse(
                    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(facility.nameAr)}',
                  ),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const filters = <String, String>{
      'nearest': 'الأقرب',
      'hospital': 'مستشفيات',
      'clinic': 'عيادات',
      'openNow': 'متاح الآن',
      'emergency24h': 'طوارئ 24 ساعة',
    };

    return Scaffold(
      body: SafePulseBackground(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'رعايتك أقرب مما تظن',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                onSubmitted: (value) {
                  query = value;
                  _load();
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'ابحث عن مستشفى أو عيادة',
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.entries
                      .map(
                        (entry) => Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(entry.value),
                            selected: filter == entry.key,
                            onSelected: (_) {
                              setState(() => filter = entry.key);
                              _load();
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: EdgeInsets.zero,
                borderRadius: 22,
                child: SizedBox(
                  height: 260,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        Transform.scale(
                          scale: mapZoom,
                          alignment: Alignment.center,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _GridMapPainter(),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          top: 12,
                          child: Column(
                            children: [
                              _MapButton(
                                icon: Icons.add,
                                onTap: () {
                                  setState(() {
                                    mapZoom = (mapZoom + 0.2).clamp(0.6, 2.0);
                                  });
                                },
                              ),
                              const SizedBox(height: 6),
                              _MapButton(
                                icon: Icons.remove,
                                onTap: () {
                                  setState(() {
                                    mapZoom = (mapZoom - 0.2).clamp(0.6, 2.0);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < facilities.length.clamp(0, 6); i++)
                          Positioned(
                            left: 70.0 + (i % 3) * 90,
                            top: 55.0 + (i ~/ 3) * 115,
                            child: GestureDetector(
                              onTap: () => _directions(facilities[i]),
                              child: Tooltip(
                                message: facilities[i].nameAr,
                                child: const Icon(
                                  Icons.location_on_rounded,
                                  size: 38,
                                  color: SafePulseColors.statusCritical,
                                ),
                              ),
                            ),
                          ),
                        const Positioned(
                          left: 120,
                          bottom: 90,
                          child: Column(
                            children: [
                              Icon(
                                Icons.my_location_rounded,
                                color: SafePulseColors.primaryMint,
                                size: 28,
                              ),
                              Text(
                                'موقعك الحالي',
                                style: TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: _MapButton(
                            icon: Icons.my_location_rounded,
                            onTap: _load,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (loading)
                const Center(child: CircularProgressIndicator())
              else if (facilities.isEmpty)
                const GlassCard(
                  child: Text(
                    'لا توجد مرافق مطابقة بالقرب منك حالياً',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                for (final facility in facilities)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      onTap: () => _directions(facility),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  facility.nameAr,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text('⭐ ${facility.rating.toStringAsFixed(1)}'),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${facility.distanceKm.toStringAsFixed(1)} كم • انتظار ${facility.waitTimeMinutes} دقيقة • ${facility.availableBeds} سرير',
                            style: const TextStyle(
                              color: SafePulseColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: [
                              if (facility.isOpenNow)
                                const Chip(label: Text('مفتوح')),
                              if (facility.isEmergency24h)
                                const Chip(label: Text('طوارئ 24 ساعة')),
                            ],
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () => _directions(facility),
                            child: const Text('الاتجاهات'),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SafePulseColors.surfaceCard,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(width: 44, height: 44, child: Icon(icon)),
      ),
    );
  }
}

class _GridMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0B2031),
    );
    final grid = Paint()
      ..color = const Color(0xFF17384B)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
