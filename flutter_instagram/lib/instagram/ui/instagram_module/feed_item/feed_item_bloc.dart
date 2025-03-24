import 'package:bloc/bloc.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';

part 'feed_item_event.dart';

part 'feed_item_state.dart';

class FeedItemBloc extends Bloc<FeedItemEvent, FeedItemState> {
  FeedItemBloc() : super(FeedItemInitial()) {
    on<PostUpdatedEvent>((event, emit) =>
        emit(PostUpdatedState(instagramPostModel: event.instagramPostModel)));
  }
}
