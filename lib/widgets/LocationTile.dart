import 'package:flutter/material.dart';
import '../models/LocationModel.dart';

class LocationTile extends StatelessWidget {
  final LocationModel location;
  final VoidCallback? onDelete;

  const LocationTile({Key? key, required this.location, this.onDelete})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Main content row
          Row(
            children: [
              // Longitude
              Expanded(
                child: _buildInfoColumn(
                  'assets/equator.png',
                  'Longitude',
                  location.longitude.toStringAsFixed(4),
                  Icons.public,
                ),
              ),
              // Address Detail
              Expanded(
                flex: 2,
                child: _buildInfoColumn(
                  'assets/location.png',
                  'Addres Detail',
                  location.address ?? 'Tidak diketahui',
                  Icons.location_on,
                ),
              ),             
              // Latitude
              Expanded(
                child: _buildInfoColumn(
                  'assets/angle.png',
                  'Latitude',
                  location.latitude.toStringAsFixed(4),
                  Icons.explore,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          //kolom bawah dengan createdAt dan tombol hapus
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // CreatedAt
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.black54,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDateTime(location.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
              
              // Delete button
              InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Color.fromARGB(255, 0, 163, 8),
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String iconPath, String label, String value, IconData fallbackIcon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          iconPath,
          height: 28,
          width: 28,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              fallbackIcon,
              size: 28,
              color: const Color(0xFF47A149),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.length > 20 ? '${value.substring(0, 17)}...' : value,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(String dateTimeStr) {
    try {
      final DateTime dt = DateTime.parse(dateTimeStr);
      final List<String> months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }
}