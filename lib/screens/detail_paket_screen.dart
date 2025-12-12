// lib/screens/detail_paket_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../models/paket_umroh.dart';
import 'formulir_pendaftaran_screen.dart';

class DetailPaketScreen extends StatefulWidget {
  final PaketUmroh paket;
  const DetailPaketScreen({super.key, required this.paket});

  @override
  State<DetailPaketScreen> createState() => _DetailPaketScreenState();
}

class _DetailPaketScreenState extends State<DetailPaketScreen>
    with TickerProviderStateMixin {
  late List<String> _itinerary;
  late List<bool> _expandedList;
  late List<AnimationController> _bounceControllers;
  late ScrollController _scrollController;

  Offset _pointer = Offset.zero;
  int? _hoveringIndex;
  int? _draggingIndex;
  double _rotationX = 0;
  double _rotationY = 0;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _itinerary = List.from(widget.paket.itinerary);
    _expandedList = List.filled(_itinerary.length, false);
    _scrollController = ScrollController();

    _bounceControllers = List.generate(
      _itinerary.length,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    for (var c in _bounceControllers) c.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getIconAndColor(String desc) {
    final lower = desc.toLowerCase();
    if (lower.contains("penerbangan")) {
      return {'icon': Icons.flight_takeoff, 'color': Colors.blue};
    }
    if (lower.contains("ibadah") || lower.contains("umrah")) {
      return {'icon': Icons.mosque, 'color': Colors.green};
    }
    if (lower.contains("city tour") || lower.contains("ziarah")) {
      return {'icon': Icons.location_city, 'color': Colors.orange};
    }
    if (lower.contains("hotel")) {
      return {'icon': Icons.hotel, 'color': Colors.purple};
    }
    return {'icon': Icons.event, 'color': Colors.grey};
  }

  Widget _buildUltraCard(int index, String item) {
    final iconData = _getIconAndColor(item);
    final isExpanded = _expandedList[index];
    final isHovering = _hoveringIndex == index;
    final isDragging = _draggingIndex == index;

    final boxShadow = [
      BoxShadow(
        color: isHovering || isDragging
            ? Colors.blue.withOpacity(0.3)
            : Colors.black12,
        blurRadius: isHovering || isDragging ? 25 : 5,
        spreadRadius: isHovering || isDragging ? 3 : 1,
        offset: const Offset(0, 5),
      )
    ];

    return MouseRegion(
      onHover: (_) => setState(() => _hoveringIndex = index),
      onExit: (_) => setState(() => _hoveringIndex = null),
      child: GestureDetector(
        key: ValueKey(item),
        onTap: () {
          setState(() => _expandedList[index] = !isExpanded);
          if (!isExpanded) _bounceControllers[index].forward(from: 0);
        },
        onPanStart: (_) => setState(() => _draggingIndex = index),
        onPanUpdate: (details) {
          setState(() {
            _pointer = details.localPosition;
            _rotationX = (_pointer.dy - 140) / 300;
            _rotationY = (_pointer.dx - MediaQuery.of(context).size.width / 2) /
                300;
            _scale = 1.05;
          });
        },
        onPanEnd: (_) {
          setState(() {
            _draggingIndex = null;
            _rotationX = 0;
            _rotationY = 0;
            _scale = 1.0;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: boxShadow,
          ),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(isHovering || isDragging ? _rotationX : 0)
              ..rotateY(isHovering || isDragging ? _rotationY : 0)
              ..scale(isHovering || isDragging ? _scale : 1),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: iconData['color'],
                  child: Icon(iconData['icon'], color: Colors.white, size: 18),
                ),
                title: Text("Hari ${index + 1}"),
                subtitle: Text(
                  item,
                  maxLines: isExpanded ? null : 1,
                  overflow: TextOverflow.ellipsis,
                ),
                initiallyExpanded: isExpanded,
                children: [
                  SizeTransition(
                    sizeFactor: _bounceControllers[index],
                    axisAlignment: -1,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(item),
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

  Widget _buildLegend() {
    final legends = [
      {
        'icon': Icons.flight_takeoff,
        'color': Colors.blue,
        'label': "Penerbangan"
      },
      {'icon': Icons.mosque, 'color': Colors.green, 'label': "Ibadah"},
      {
        'icon': Icons.location_city,
        'color': Colors.orange,
        'label': "City Tour / Ziarah"
      },
      {'icon': Icons.hotel, 'color': Colors.purple, 'label': "Hotel"},
      {'icon': Icons.event, 'color': Colors.grey, 'label': "Lainnya"},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = (constraints.maxWidth ~/ 180).clamp(2, 4);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 3.5,
          children: legends.map((legend) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1.0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                final scale = 0.95 + (0.05 * value);
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - value) * 20),
                    child: Transform.scale(scale: scale, child: child),
                  ),
                );
              },
              child: Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        backgroundColor: legend['color'] as Color,
                        radius: 12,
                        child: Icon(
                          legend['icon'] as IconData,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          legend['label'] as String,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final paket = widget.paket;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FormulirPendaftaranScreen(paketUmroh: paket),
            ),
          );
        },
        label: const Text("Daftar"),
        icon: const Icon(Icons.edit),
      ),
      body: Stack(
        children: [
          // Parallax Background
          Positioned.fill(
            child: paket.gambar != null
                ? AnimatedBuilder(
                    animation: _scrollController,
                    builder: (context, _) {
                      double offset =
                          (_scrollController.hasClients ? _scrollController.offset : 0) *
                              0.3;
                      return Transform.translate(
                        offset: Offset(0, -offset),
                        child: CachedNetworkImage(
                          imageUrl: paket.gambar!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey.shade300,
                            highlightColor: Colors.grey.shade100,
                            child: Container(color: Colors.white),
                          ),
                          errorWidget: (context, url, error) =>
                              Container(color: Colors.grey.shade300),
                        ),
                      );
                    },
                  )
                : Container(color: Colors.grey.shade300),
          ),
          ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _itinerary.length + 1,
            onReorder: (oldIndex, newIndex) {
              if (oldIndex == _itinerary.length ||
                  newIndex > _itinerary.length - 1) return;
              setState(() {
                if (newIndex > oldIndex) newIndex -= 1;
                final item = _itinerary.removeAt(oldIndex);
                _itinerary.insert(newIndex, item);

                final expanded = _expandedList.removeAt(oldIndex);
                _expandedList.insert(newIndex, expanded);

                final controller = _bounceControllers.removeAt(oldIndex);
                _bounceControllers.insert(newIndex, controller);
              });
            },
            itemBuilder: (context, index) {
              if (index < _itinerary.length) {
                return _buildUltraCard(index, _itinerary[index]);
              } else {
                return Padding(
                  key: const ValueKey('legend'),
                  padding: const EdgeInsets.only(top: 16),
                  child: _buildLegend(),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
