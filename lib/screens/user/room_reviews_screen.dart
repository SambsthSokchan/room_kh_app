import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/room_comment_model.dart';
import '../../models/room_model.dart';
import '../../models/room_rating_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/api_service.dart';
import '../../services/review_service.dart';
import '../../utils/date_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';

/// Ratings & Comments screen wired to `/api/room-ratings` and `/api/room-comments`.
class RoomReviewsScreen extends StatefulWidget {
  final RoomModel room;

  const RoomReviewsScreen({super.key, required this.room});

  @override
  State<RoomReviewsScreen> createState() => _RoomReviewsScreenState();
}

class _RoomReviewsScreenState extends State<RoomReviewsScreen> {
  final _reviewController = TextEditingController();
  final _commentController = TextEditingController();

  int _selectedStars = 5;
  bool _isLoading = true;
  bool _isSubmittingRating = false;
  bool _isSubmittingComment = false;
  String? _error;

  List<RoomRatingModel> _ratings = const [];
  List<RoomCommentModel> _comments = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _reviewController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final service = context.read<ReviewService>();
      final token = context.read<AuthProvider>().token;
      final results = await Future.wait([
        service.fetchRatings(widget.room.roomId, token: token),
        service.fetchComments(widget.room.roomId, token: token),
      ]);
      if (!mounted) return;
      setState(() {
        _ratings = results[0] as List<RoomRatingModel>;
        _comments = results[1] as List<RoomCommentModel>;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unexpected error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _submitRating() async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmittingRating = true);
    try {
      await context.read<ReviewService>().submitRating(
            token: token,
            roomId: widget.room.roomId,
            score: _selectedStars,
            review: _reviewController.text,
          );
      if (!mounted) return;
      _reviewController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('rating_submitted')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      await _loadData();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unexpected error: $e'),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingRating = false);
    }
  }

  Future<void> _submitComment() async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    final content = _commentController.text.trim();
    if (token == null || token.isEmpty) return;
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(lang.t('write_comment_hint'))),
      );
      return;
    }

    setState(() => _isSubmittingComment = true);
    try {
      await context.read<ReviewService>().submitComment(
            token: token,
            roomId: widget.room.roomId,
            content: content,
          );
      if (!mounted) return;
      _commentController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('comment_posted')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      await _loadData();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unexpected error: $e'),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmittingComment = false);
    }
  }

  Future<void> _deleteRating(int ratingId) async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    try {
      await context.read<ReviewService>().deleteRating(
            token: token,
            ratingId: ratingId,
          );
      await _loadData();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _deleteComment(int commentId) async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    try {
      await context.read<ReviewService>().deleteComment(
            token: token,
            commentId: commentId,
          );
      await _loadData();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final currentUserId = context.watch<AuthProvider>().user?.userId;

    final avgRating = _ratings.isEmpty
        ? widget.room.averageRating
        : _ratings.map((r) => r.score).reduce((a, b) => a + b) /
            _ratings.length;
    final totalCount = _ratings.isEmpty
        ? widget.room.ratingCount
        : _ratings.length;

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Material(
                    color: ThemeConfig.surfaceCard,
                    shape: const CircleBorder(
                      side: BorderSide(color: ThemeConfig.border),
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t('ratings_and_reviews'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: ThemeConfig.textDark,
                          ),
                        ),
                        Text(
                          widget.room.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: ThemeConfig.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const LanguageToggleChip(),
                ],
              ),
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: _isLoading
                  ? LoadingWidget(message: lang.t('loading'))
                  : _error != null
                      ? ErrorStateWidget(
                          title: lang.t('unable_to_load_dashboard'),
                          message: _error!,
                          retryLabel: lang.t('retry'),
                          onRetry: _loadData,
                        )
                      : RefreshIndicator(
                          color: ThemeConfig.primaryEmerald,
                          onRefresh: _loadData,
                          child: ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              // Rating summary & distribution card
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Column(
                                        children: [
                                          Text(
                                            avgRating.toStringAsFixed(1),
                                            style: const TextStyle(
                                              fontSize: 30,
                                              fontWeight: FontWeight.w800,
                                              color: ThemeConfig.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: List.generate(
                                              5,
                                              (i) => Icon(
                                                i < avgRating.round()
                                                    ? Icons.star_rounded
                                                    : Icons.star_border_rounded,
                                                size: 14,
                                                color: const Color(0xFFF59E0B),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '$totalCount ${lang.t('reviews_count_suffix')}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: ThemeConfig.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 20),
                                      Expanded(
                                        child: Column(
                                          children: [5, 4, 3, 2, 1].map((star) {
                                            final count = _ratings
                                                .where((r) => r.score == star)
                                                .length;
                                            final ratio = _ratings.isEmpty
                                                ? (star == 5
                                                    ? 0.72
                                                    : star == 4
                                                        ? 0.2
                                                        : 0.08)
                                                : count / _ratings.length;
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 2,
                                              ),
                                              child: Row(
                                                children: [
                                                  SizedBox(
                                                    width: 12,
                                                    child: Text(
                                                      '$star',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: ThemeConfig
                                                            .textMuted,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        4,
                                                      ),
                                                      child:
                                                          LinearProgressIndicator(
                                                        value: ratio.clamp(
                                                          0.0,
                                                          1.0,
                                                        ),
                                                        minHeight: 6,
                                                        backgroundColor:
                                                            ThemeConfig
                                                                .surfaceContainer,
                                                        color: star >= 4
                                                            ? ThemeConfig
                                                                .primaryEmerald
                                                            : const Color(
                                                                0xFFF59E0B,
                                                              ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Interactive 1-5 star rating form
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.t('rate_this_room'),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          ...List.generate(5, (index) {
                                            final star = index + 1;
                                            return IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: () => setState(
                                                () => _selectedStars = star,
                                              ),
                                              icon: Icon(
                                                star <= _selectedStars
                                                    ? Icons.star_rounded
                                                    : Icons
                                                        .star_border_rounded,
                                                color: const Color(0xFFF59E0B),
                                                size: 30,
                                              ),
                                            );
                                          }),
                                          const Spacer(),
                                          Text(
                                            '$_selectedStars / 5',
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: ThemeConfig.textDark,
                                            ),
                                          ),
                                        ],
                                      ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _reviewController,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  hintText: lang.t('write_review_hint'),
                                ),
                              ),
                              const SizedBox(height: 12),
                              CustomButton(
                                label: lang.t('submit_rating'),
                                isLoading: _isSubmittingRating,
                                onPressed: _submitRating,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Ratings list
                      if (_ratings.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            lang.t('no_reviews_yet'),
                            style: const TextStyle(color: ThemeConfig.textMuted),
                          ),
                        )
                      else
                        ..._ratings.map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        r.userName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 16,
                                      color: Color(0xFFF59E0B),
                                    ),
                                    const SizedBox(width: 2),
                                    Text('${r.score}'),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (r.review.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(r.review),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      AppDateUtils.formatShortDate(r.createdAt),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: ThemeConfig.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: r.userId == currentUserId
                                    ? IconButton(
                                        tooltip: lang.t('delete'),
                                        onPressed: () =>
                                            _deleteRating(r.ratingId),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: ThemeConfig.errorRed,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 12),
                      Text(
                        lang.t('comments_qa'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              decoration: InputDecoration(
                                hintText: lang.t('write_comment_hint'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed:
                                _isSubmittingComment ? null : _submitComment,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(76, 48),
                            ),
                            child: Text(lang.t('post_comment')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._comments.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              title: Text(
                                c.userName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(c.content),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppDateUtils.formatShortDate(c.createdAt),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: ThemeConfig.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: c.userId == currentUserId
                                  ? IconButton(
                                      tooltip: lang.t('delete'),
                                      onPressed: () =>
                                          _deleteComment(c.commentId),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: ThemeConfig.errorRed,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ),
          ],
        ),
      ),
    );
  }
}
