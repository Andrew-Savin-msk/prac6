import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// ---- Модель достижения ----
class Achievement {
  final String title;
  final String description;
  final String imageUrl;
  final bool isUnlocked;

  const Achievement({
    required this.title,
    required this.description,
    required this.imageUrl,
    this.isUnlocked = false,
  });
}

/// ---- Данные профиля/ачивок (заглушка) ----
class AchievementService {
  List<Achievement> getAchievements() => const [
    Achievement(
      title: 'Первый шаг',
      description: 'Создана первая цель',
      imageUrl:
      'https://cdn-icons-png.flaticon.com/512/845/845646.png', // зелёная галочка
      isUnlocked: true,
    ),
    Achievement(
      title: 'Настойчивость',
      description: '5 целей подряд',
      imageUrl:
      'https://cdn-icons-png.flaticon.com/512/992/992700.png', // глобус
      isUnlocked: true,
    ),
    Achievement(
      title: 'Мастер планирования',
      description: '10 подцелей',
      imageUrl:
      'https://cdn-icons-png.flaticon.com/512/992/992651.png', // трофей
      isUnlocked: false,
    ),
    Achievement(
      title: 'Ежедневная серия',
      description: 'Серия 7 дней',
      imageUrl:
      'https://cdn-icons-png.flaticon.com/512/992/992651.png', // трофей (повтор ок)
      isUnlocked: false,
    ),
    Achievement(
      title: 'Целеустремлённый',
      description: 'Цель с подцелями',
      imageUrl:
      'https://cdn-icons-png.flaticon.com/512/992/992680.png', // гора/пик
      isUnlocked: true,
    ),
    Achievement(
      title: 'Легенда целей',
      description: 'Все цели закрыты',
      imageUrl:
      'https://cdn-icons-png.flaticon.com/512/992/992651.png', // трофей
      isUnlocked: false,
    ),
  ];
}

/// ---- Фильтр для ачивок ----
enum AchievementsFilter { all, unlocked, locked }

/// ---- Экран профиля ----
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = AchievementService();
  AchievementsFilter _filter = AchievementsFilter.all;

  @override
  Widget build(BuildContext context) {
    final all = _service.getAchievements();
    final unlocked = all.where((a) => a.isUnlocked).toList();
    final locked = all.where((a) => !a.isUnlocked).toList();

    final list = switch (_filter) {
      AchievementsFilter.all => all,
      AchievementsFilter.unlocked => unlocked,
      AchievementsFilter.locked => locked,
    };

    final progress = all.isEmpty ? 0.0 : unlocked.length / all.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Адаптивное количество колонок по ширине экрана
          final tileTargetWidth = 200.0;
          final crossAxisCount =
          (constraints.maxWidth / tileTargetWidth).floor().clamp(2, 6);

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _Header(progress: progress, total: all.length, unlocked: unlocked.length)),
              SliverToBoxAdapter(child: _Filters(filter: _filter, onChanged: (v) => setState(() => _filter = v))),
              if (list.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: .95,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, i) => _AchievementCard(achievement: list[i]),
                      childCount: list.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// ---- Шапка профиля: аватар, имя, прогресс, статистика ----
class _Header extends StatelessWidget {
  final double progress;
  final int total;
  final int unlocked;

  const _Header({
    required this.progress,
    required this.total,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cs.primaryContainer, cs.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Аватар (можно заменить на сеть/фото пользователя)
            CircleAvatar(
              radius: 32,
              backgroundColor: cs.primary,
              child: Text(
                'Я',
                style: TextStyle(
                  color: cs.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Мой профиль',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: progress, minHeight: 8),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StatChip(label: 'Ачивок', value: '$unlocked/$total'),
                      _StatChip(label: 'Прогресс', value: '${(progress * 100).round()}%'),
                      const _StatChip(label: 'Серия', value: '—'), // заглушка
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(color: cs.onSecondaryContainer)),
          const SizedBox(width: 6),
          Text(value,
              style: TextStyle(
                  color: cs.onSecondaryContainer, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// ---- Фильтры (Все / Открытые / Закрытые) ----
class _Filters extends StatelessWidget {
  final AchievementsFilter filter;
  final ValueChanged<AchievementsFilter> onChanged;

  const _Filters({required this.filter, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Все'),
            selected: filter == AchievementsFilter.all,
            onSelected: (_) => onChanged(AchievementsFilter.all),
          ),
          ChoiceChip(
            label: const Text('Открытые'),
            selected: filter == AchievementsFilter.unlocked,
            onSelected: (_) => onChanged(AchievementsFilter.unlocked),
          ),
          ChoiceChip(
            label: const Text('Закрытые'),
            selected: filter == AchievementsFilter.locked,
            onSelected: (_) => onChanged(AchievementsFilter.locked),
          ),
        ],
      ),
    );
  }
}

/// ---- Карточка ачивки (плотная, «упакованная») ----
class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget image = CachedNetworkImage(
      imageUrl: achievement.imageUrl,
      fadeInDuration: const Duration(milliseconds: 200),
      imageBuilder: (context, provider) {
        Widget img = Container(
          decoration: BoxDecoration(
            image: DecorationImage(image: provider, fit: BoxFit.cover),
          ),
        );
        if (!achievement.isUnlocked) {
          // Сделаем залоченные серыми
          img = ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0,      0,      0,      1, 0,
            ]),
            child: img,
          );
        }
        return img;
      },
      placeholder: (context, _) => const Center(child: CircularProgressIndicator()),
      errorWidget: (context, _, __) => const Center(child: Icon(Icons.error)),
    );

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          showDialog<void>(
            context: context,
            builder: (_) => _AchievementDialog(achievement: achievement),
          );
        },
        child: Column(
          children: [
            // Квадратная обложка
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  image,
                  // Плавное затемнение снизу — для читаемости текста
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0, .6),
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                  // Заголовок на обложке
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Text(
                      achievement.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (!achievement.isUnlocked)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text('Заблокировано',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Подпись
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Text(
                achievement.description,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---- Диалог с подробностями ачивки ----
class _AchievementDialog extends StatelessWidget {
  final Achievement achievement;
  const _AchievementDialog({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(achievement.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: CachedNetworkImage(
              imageUrl: achievement.imageUrl,
              fit: BoxFit.cover,
              placeholder: (c, _) =>
              const Center(child: CircularProgressIndicator()),
              errorWidget: (c, _, __) => const Icon(Icons.error),
            ),
          ),
          const SizedBox(height: 12),
          Text(achievement.description),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                achievement.isUnlocked ? Icons.verified : Icons.lock,
                color: achievement.isUnlocked ? Colors.green : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(achievement.isUnlocked ? 'Открыто' : 'Заблокировано'),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          child: const Text('Закрыть'),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// ---- Пустое состояние ----
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.emoji_events_outlined, size: 64, color: cs.primary),
          const SizedBox(height: 12),
          const Text('Пока здесь пусто'),
          const SizedBox(height: 4),
          Text(
            'Выполняйте цели, чтобы открывать ачивки',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
