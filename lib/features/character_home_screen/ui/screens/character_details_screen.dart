import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/model/character_model.dart';
import '../widgets/character_episodes_list.dart';
import '../widgets/info_card.dart';
import '../widgets/info_list_tile.dart';

class CharacterDetailsScreen extends StatelessWidget {
  final CharacterModel character;

  const CharacterDetailsScreen({super.key, required this.character});

  // status color logic: alive = green, dead = red, unknown = grey
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'alive':
        return Colors.green;
      case 'dead':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(character.status);
    return Scaffold(
      backgroundColor: Theme
          .of(context)
          .scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          //1- appbar with animation with scroll
          SliverAppBar(
            expandedHeight: MediaQuery.of(context).size.height * 0.45,
            pinned: true,
            //fixed appbar after scrolling
            elevation: 0,
            backgroundColor: Theme
                .of(context)
                .scaffoldBackgroundColor,
            iconTheme: IconThemeData(color: AppColors.lightSurface),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16,),
              centerTitle: false,
              title: Text(
                character.name,
                style: Theme
                    .of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(fontSize: 20, color: AppColors.lightSurface,
                    shadows: const [
                      Shadow(color: Colors.black45,
                          blurRadius: 6,
                          offset: Offset(0, 2)),
                    ]),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // image with hero animation
                  Hero(
                    tag: character.id,
                    child: CachedNetworkImage(
                      imageUrl: character.image,
                      fit: BoxFit.cover,
                      imageBuilder: (context, imageProvider) =>
                          Container(
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: imageProvider,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                      placeholder: (context, url) =>
                          Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: Theme
                                .of(context)
                                .scaffoldBackgroundColor
                                .withOpacity(0.3),),
                      errorWidget: (context, url, error) =>
                          Container(
                            color: Theme
                                .of(context)
                                .scaffoldBackgroundColor
                                .withOpacity(0.2),
                            child: Icon(
                              Icons.broken_image_outlined, color: Theme
                                .of(context)
                                .hintColor, size: 40,),
                          ),
                    ),
                  ),
                  // black gradient overlay for better text visibility whatever the image colors are
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.6, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          //2- details content
          _CharacterDetailsBody(character: character, statusColor: statusColor),
        ],
      ),
    );
  }
}

class _CharacterDetailsBody extends StatelessWidget {
  final CharacterModel character;
  final Color statusColor;

  const _CharacterDetailsBody({
    required this.character,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // (Status & Species)
            _buildSectionTitle(context, 'Core Information'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: InfoCard(
                    title: 'Status',
                    value: character.status,
                    icon: Icons.circle,
                    iconColor: statusColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InfoCard(
                    title: 'Species',
                    value: character.species,
                    icon: Icons.fingerprint_rounded,
                      iconColor: Theme
                          .of(context)
                          .primaryColor
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // (Gender & Type)
            Row(
              children: [
                Expanded(
                  child: InfoCard(
                    title: 'Gender',
                    value: character.gender,
                    icon:
                        character.gender.toLowerCase() == 'male'
                            ? Icons.male_rounded
                            : character.gender.toLowerCase() == 'female'
                            ? Icons.female_rounded
                            : Icons.wc_rounded,
                      iconColor: Theme
                          .of(context)
                          .primaryColor
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InfoCard(
                    title: 'Type',
                      value: character.type.isEmpty ? 'Normal Type' : character
                          .type,
                    icon: Icons.bubble_chart_rounded,
                      iconColor: Theme
                          .of(context)
                          .primaryColor
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            // (زي الـ Origin أو الـ Location)
            _buildSectionTitle(context, 'Origin & Location'),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme
                    .of(context)
                    .cardTheme
                    .color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme
                    .of(context)
                    .hintColor),
              ),
              child: Column(
                children: [
                  InfoListTile(
                    title: 'Origin Planet',
                    subtitle: character.origin.name,
                    icon: Icons.public,
                  ),
                  Divider(height: 24, thickness: 0.5, color: Theme
                      .of(context)
                      .hintColor,),
                  InfoListTile(
                    title: 'Current Location',
                    subtitle: character.location.name,
                    icon: Icons.location_on_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildSectionTitle(context, 'Featured Episodes'),
            const SizedBox(height: 12),
            CharacterEpisodesList(episodesUrls: character.episode),
          ],
        ),
      ),
    );
  }

  //widget for section titles like "Core Information", "Origin & Location", "Featured Episodes"
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
        title, style: Theme
        .of(context)
        .textTheme
        .bodyLarge
    );
  }
}
