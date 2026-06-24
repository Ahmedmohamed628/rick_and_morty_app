import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';


class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    this.id,
    this.image,
    this.name,
    this.status,
    this.species,
    this.type,
    this.gender,
  });

  final int? id;
  final String? image;
  final String? name;
  final String? status;
  final String? species;
  final String? type;
  final String? gender;

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'alive':
        return Colors.green;
      case 'dead':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getGenderIcon(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
        return Icons.male;
      case 'female':
        return Icons.female;
      default:
        return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // upper part (character image with type badge)
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Positioned.fill(
                  child: (image == null || image!.trim().isEmpty ||
                      !image!.startsWith('http')) ?
                  Container(
                    color: Theme
                        .of(context)
                        .scaffoldBackgroundColor
                        .withOpacity(0.2),
                    child: Icon(Icons.broken_image_outlined, color: Theme
                        .of(context)
                        .hintColor, size: 40,),)
                      : Hero(
                    tag: id!,
                    child: CachedNetworkImage(
                      imageUrl: image ?? "",
                      fit: BoxFit.cover,
                      fadeInDuration: const Duration(milliseconds: 300),
                      placeholder: (context, url) =>
                          Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: Theme
                                .of(context)
                                .scaffoldBackgroundColor
                                .withOpacity(0.3),
                          ),
                      errorWidget: (context, url, error) =>
                          Container(
                            color: Theme
                                .of(context)
                                .scaffoldBackgroundColor
                                .withOpacity(0.2),
                            child: Icon(Icons.broken_image_outlined,
                              color: Theme
                                  .of(context)
                                  .hintColor, size: 40,),
                          ),
                    ),
                  ),
                ),
                // type with semi-transparent background for better readability
                if (type != null && type!.isNotEmpty)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        type!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          //lower part (character details)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // name
                Text(
                    name ?? 'Unknown',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme
                        .of(context)
                        .textTheme
                        .bodyLarge),
                const SizedBox(height: 6),
                // status and species in one line with a colored dot indicator for status
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${status ?? 'Unknown'} - ${species ?? 'Unknown'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme
                            .of(context)
                            .textTheme
                            .bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // gender with icon
                Row(
                  children: [
                    Icon(
                      _getGenderIcon(gender),
                      size: 16,
                      color: Theme
                          .of(context)
                          .primaryColor,
                      // Colors.deepPurple[400],
                    ),
                    const SizedBox(width: 4),
                    Text(gender ?? 'Unknown', style: Theme
                        .of(context)
                        .textTheme
                        .bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}